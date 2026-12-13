#!/usr/bin/env bash
# ==============================================================================
# 安溯·知源 VeriTrace —— 新服务器一键初始化（Ubuntu 22.04，2 核 2G 优化版）
#
# 前置：先把下面这些文件上传到 /tmp（保持文件名不变）
#   /tmp/nongye.jar                  ← 项目根 target/nongye-0.0.1-SNAPSHOT.jar
#   /tmp/nongyeplus.sql              ← 项目根 nongyeplus.sql
#   /tmp/missing_tables.sql          ← deploy/missing_tables.sql
#   /tmp/upgrade_trust_consumer.sql  ← sql/
#   /tmp/upgrade_ai_evidence.sql     ← sql/
#   /tmp/ai_knowledge.sql            ← sql/
#   /tmp/trust_promise_seed.sql      ← sql/
#   /tmp/consumer_knowledge_seed.sql ← sql/
#   /tmp/demo_trust_scenarios.sql    ← sql/
#
# 用法（root）：
#   bash setup-new-host.sh http://<新公网IP> '<数据库密码>' ['<百炼API-Key>']
#   例：bash setup-new-host.sh http://1.2.3.4 'Nongye@2026' 'sk-xxxx'
# ==============================================================================
set -euo pipefail

BASE_URL="${1:?用法: setup-new-host.sh <APP_BASE_URL> <DB_PASSWORD> [AI_API_KEY]}"
DB_PASS="${2:?缺少数据库密码}"
AI_KEY="${3:-}"

DB_NAME="nongyeplus"
DB_USER="nongye"
APP_DIR="/opt/nongye"
JAR_SRC="/tmp/nongye.jar"

log(){ echo -e "\n\033[1;32m==> $*\033[0m"; }
warn(){ echo -e "\033[1;33m[!] $*\033[0m"; }

[ "$(id -u)" = "0" ] || { echo "请用 root 运行"; exit 1; }
[ -f "$JAR_SRC" ] || { echo "缺少 $JAR_SRC，请先上传 jar"; exit 1; }

# ---------------------------------------------------------------- 1. 交换分区
# 2G 内存跑 MySQL + JVM 容易 OOM，先加 2G swap 兜底
log "检查 swap"
if [ "$(free -m | awk '/Swap:/{print $2}')" -lt 1024 ]; then
  fallocate -l 2G /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=2048
  chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
  grep -q '/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
  echo "  已创建 2G swap"
else
  echo "  已有 swap，跳过"
fi

# ---------------------------------------------------------------- 2. 安装依赖
log "安装 JDK17 / MySQL / Nginx"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y openjdk-17-jre-headless mysql-server nginx curl
systemctl enable --now mysql nginx

# ---------------------------------------------------------------- 3. MySQL 调优
log "MySQL 低内存调优"
cat >/etc/mysql/mysql.conf.d/zz-nongye.cnf <<'EOF'
[mysqld]
innodb_buffer_pool_size = 128M
innodb_log_buffer_size  = 16M
max_connections         = 50
table_open_cache        = 200
performance_schema      = OFF
character-set-server    = utf8mb4
EOF
systemctl restart mysql

# ---------------------------------------------------------------- 4. 建库建账号
log "创建数据库与账号"
mysql -e "CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
mysql -e "CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED WITH mysql_native_password BY '$DB_PASS';"
mysql -e "ALTER USER '$DB_USER'@'localhost' IDENTIFIED WITH mysql_native_password BY '$DB_PASS';"
mysql -e "GRANT ALL PRIVILEGES ON \`$DB_NAME\`.* TO '$DB_USER'@'localhost'; FLUSH PRIVILEGES;"

# ---------------------------------------------------------------- 5. 导入数据
# 顺序必须与 deploy-nongye.sh 一致：基础 8 表 → 补 6 表 → 升级列 → 种子数据
log "导入数据（基础表 → 缺失表 → 升级脚本 → 种子数据）"
mysql "$DB_NAME" < /tmp/nongyeplus.sql            && echo "  基础表 OK"
[ -f /tmp/missing_tables.sql ] && mysql "$DB_NAME" < /tmp/missing_tables.sql && echo "  缺失 6 表 OK"
for f in upgrade_trust_consumer.sql upgrade_ai_evidence.sql ai_knowledge.sql \
         trust_promise_seed.sql consumer_knowledge_seed.sql demo_trust_scenarios.sql; do
  [ -f "/tmp/$f" ] && mysql "$DB_NAME" < "/tmp/$f" && echo "  $f OK"
done

# ---------------------------------------------------------------- 6. 应用与配置
log "部署应用"
mkdir -p "$APP_DIR/uploads"
cp "$JAR_SRC" "$APP_DIR/nongye.jar"

cat >/etc/nongye.env <<EOF
DB_USERNAME=$DB_USER
DB_PASSWORD=$DB_PASS
AI_API_KEY=$AI_KEY
AI_AGENT_MODEL=qwen-plus
AI_VL_MODEL=qwen3-vl-plus
AI_EMBEDDING_MODEL=text-embedding-v3
APP_BASE_URL=$BASE_URL
EOF
chmod 600 /etc/nongye.env

# 2G 机器的 JVM 参数：堆上限 768M，给 MySQL 和系统留出余量
cat >/etc/systemd/system/nongye.service <<'EOF'
[Unit]
Description=Nongye VeriTrace Platform (Spring Boot 4)
After=network.target mysql.service

[Service]
Type=simple
User=root
WorkingDirectory=/opt/nongye
EnvironmentFile=/etc/nongye.env
ExecStart=/usr/bin/java -Xms256m -Xmx768m -XX:MaxMetaspaceSize=192m -jar /opt/nongye/nongye.jar --server.port=8081
SuccessExitStatus=143
Restart=on-failure
RestartSec=10
StandardOutput=append:/opt/nongye/app.log
StandardError=append:/opt/nongye/app.log

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable nongye
systemctl restart nongye

# ---------------------------------------------------------------- 7. Nginx 反代
log "配置 Nginx（80 → 8081）"
cat >/etc/nginx/sites-available/nongye.conf <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    client_max_body_size 50m;

    gzip on;
    gzip_comp_level 6;
    gzip_min_length 1024;
    gzip_vary on;
    gzip_proxied any;
    gzip_types text/plain text/css application/json application/javascript application/x-javascript text/javascript text/xml application/xml application/xml+rss image/svg+xml font/woff2;

    location /app/assets/ {
        proxy_pass http://127.0.0.1:8081;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header Accept-Encoding "";
        proxy_hide_header Cache-Control;
        proxy_hide_header Pragma;
        add_header Cache-Control "public, max-age=2592000, immutable";
    }

    location / {
        proxy_pass http://127.0.0.1:8081;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 30s;
        proxy_read_timeout 180s;
        proxy_send_timeout 180s;
    }
}
EOF
ln -sf /etc/nginx/sites-available/nongye.conf /etc/nginx/sites-enabled/nongye.conf
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx

# ---------------------------------------------------------------- 8. 自检
log "等待应用启动（最多 90 秒）"
for i in $(seq 1 45); do
  code=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8081/ || true)
  [ "$code" = "200" ] && break
  sleep 2
done

echo
echo "----- 自检结果 -----"
echo "后端直连 8081 : $(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8081/)"
echo "Nginx  80 首页 : $(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1/)"
echo "溯源页示例     : $(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1/trace/TZ202603001001)"
echo "表数量         : $(mysql -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME';")"
echo "内存占用       : $(free -m | awk '/Mem:/{print "已用 "$3"M / 共 "$2"M"}')"
echo
warn "别忘了在云控制台安全组放行 80 端口入方向，否则外网访问不到。"
echo "公网地址：$BASE_URL/"
echo "消费者扫码页：$BASE_URL/trace/TZ202603001001"