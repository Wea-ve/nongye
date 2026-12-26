# 安溯·知源 VeriTrace

[![CI](https://github.com/Wea-ve/nongye/actions/workflows/ci.yml/badge.svg)](https://github.com/Wea-ve/nongye/actions/workflows/ci.yml)
![Java](https://img.shields.io/badge/Java-17-2f6f4f)
![Vue](https://img.shields.io/badge/Vue-3%20%2B%20TS-42b883)
![Tests](https://img.shields.io/badge/tests-38%20passed-brightgreen)

> AI 驱动可信溯源决策平台 —— 从"扫码看报告"到"消费者长期信任关系"

## 一句话定位

传统溯源解决"信息展示"，**安溯·知源解决"消费决策"**：扫码后不只告诉你"检了什么"，还告诉你**这批菜该不该买、怎么存、出了问题谁负责、下次什么时候该再买**。

## 核心差异化（相对常规"溯源 + AI 问答"项目）

| 能力 | 常规做法 | 本项目做法 |
|---|---|---|
| 可信度评估 | 展示一份检测报告 | **AI 可信指数**：确定性规则引擎五维打分（检测 30 / 农事 20 / 安全间隔期 20 / 流转 20 / 新鲜度 10），红黄绿分级，**每项可展开查看真实证据**，非大模型主观打分 |
| 消费者理解 | 罗列数据表格 | **决策翻译**：把数据翻译成"建议购买 / 可以买注意核对 / 建议谨慎"+ 放心理由 + 风险提示 + 保存建议 |
| 信任来源 | 只有平台背书 | **农户事前承诺 + 系统自动兑现判定**：新鲜承诺（采收→入库耗时）、采收期承诺、品质承诺、售后承诺（按售后工单是否闭环判定），按真实流转/检测/工单数据自动判定，不可事后篡改；溯源页给出兑现得分（0–10） |
| 售后服务 | 提交投诉后无下文 | **SLA 倒计时 + 超时自动升级**：首次回复时间打点，超时工单标红并进入管理员红色角标，消费者端实时看到处理进度条 |
| AI 助手 | 单批次一次性问答 | **信任者长期上下文**：邀请码注册建档 → 关注农场/批次 → 常购订阅 → 助手注入消费者身份与历史事件，可用工具查询"我常买什么""上次那个批次怎么样" |
| 数据防篡改 | 记录存库，可被直接改库 | **流转哈希链**：每条流转记录 `record_hash = SHA-256(业务字段 + 上一条哈希)`，任何一条被改库，整链校验立即定位到断点（管理端可演示） |
| AI 费用与滥用 | 无限制，token 不可控 | **限流 + 成本计量**：单会话 10 次/分钟、200 次/日，超限直接兜底；每轮按 token 估算花费写日志，可核算单轮成本 |
| AI 数据接入 | 只能问本系统内置问题 | **MCP Server**：溯源查询与 AI 问答封装为标准 MCP 工具，Claude Desktop 等任意 MCP 客户端可直接调用真实溯源数据 |
| 提问方式 | 只能键盘输入 | **键盘 / 拍照 / 语音三通道**：浏览器原生 Web Speech API 语音提问，识别结果实时回填输入框 |
| AI 过程可见 | 只看到一个 loading | **四阶段可视化**：理解问题 → 调用工具 → 生成回答 → 核对依据，配合工具徽章与来源列表 |

> **作品形态**：以前端 Web 应用为呈现主体（Vue3 + TypeScript + Vite），后端 Spring Boot 仅作为 AI 能力与数据接入层。

## 技术栈

- **前端（作品主体）**：Vue 3 + TypeScript（strict）+ Vite + Element Plus + ECharts；组件化拆分、路由守卫、SSE 流式渲染、按需引入与代码分割，构建产物 `static/app/`
- **AI 能力接入层**：Spring Boot 4 / Java 17 / MyBatis，仅承担模型调用、工具编排与数据接口，不承担作品交互
- **AI 模型**：通义千问 `qwen-plus`（function calling Agent，5+3 工具）、`qwen3-vl-plus`（图片识别）、`text-embedding-v3`（RAG 向量检索，126 条知识：农事标准 102 + 消费科普 24）
- **工具协议**：MCP（Model Context Protocol）Server，stdio + JSON-RPC 2.0，零依赖 Node 实现
- **数据**：MySQL 8

## 整体架构

```
┌──────────────────────────── 浏览器（Vue3 + TS + Vite）────────────────────────────┐
│  消费者端：溯源详情 / 决策翻译 / 投诉 / 信任者首页 / 消费助手(AiChat SSE 流式)        │
│  三角色端：农户 / 经销商 / 管理员（权限隔离，各见各的批次与工单）                     │
└──────────────────────────────────────────┬───────────────────────────────────────┘
                                             │ axios / REST（{code, msg, data}）
┌──────────────────────────── Spring Boot 4（Java 17）─────────────────────────────┐
│  Controller 层  →  页面控制器 + api 子包（公开溯源 / 消费者 / 农户 / 经销商 / 管理）  │
│  Service 层：                                                                       │
│   ├─ TrustScoreService   规则引擎五维可信指数（检测/农事/间隔期/流转/新鲜度）         │
│   ├─ TrustPromiseService  事前承诺与自动兑现判定                                     │
│   ├─ AgentService        function calling 多轮循环 + SSE + 工具徽章 + sources 依据  │
│   ├─ KnowledgeService    向量入库 / 余弦 top-k / 关键词降级                          │
│   └─ AiSafetyService     输入拦截 + 输出兜底                                        │
│  基础设施：TokenAuthFilter 令牌鉴权 · 统一软删除 deleted=0 · 写操作 @Transactional   │
└───────────────┬───────────────────────────────┬───────────────────────────────────┘
                │                                 │
        ┌───────▼────────┐               ┌────────▼─────────┐
        │ MySQL 8 数据库   │               │ 通义千问 AI 层    │
        │ 批次/农事/检测/   │               │ qwen-plus 对话    │
        │ 流转/承诺/投诉/   │               │ qwen3-vl 图片识别 │
        │ 知识/消费事件     │               │ embedding 向量检索│
        └──────────────────┘               └──────────────────┘
```

**请求主链路**：前端发起 → Controller 鉴权与参数校验 → Service 预取业务数据 → Agent 按需调用工具 / RAG 检索 → 安全过滤后返回 → 前端流式渲染并展示工具徽章与依据来源。

## 目录结构

```
src/main/java/org/example/nongye/
├── controller/           页面控制器 + REST（api 子包返回 {code,msg,data}）
│   └── api/              ApiTraceController（公开溯源）/ ApiConsumerController（信任者）
│                         ApiFarmerController / ApiDealerController / ApiAdminController / AiController
├── service/              AgentService（function calling）/ TrustScoreService（确定性评分）
│                         TrustPromiseService（承诺兑现）/ KnowledgeService（RAG）/ AiSafetyService
├── config/               WebConfig / TokenAuthFilter / LoginInterceptor / ComplaintScheduledTask（SLA 扫描）
├── entity/ mapper/       数据实体与注解式 Mapper
└── util/                 二维码、局域网 IP 探测等

frontend/src/
├── views/consumer/       溯源详情 / 投诉 / 邀请注册 / 信任者首页 / 消费助手
├── views/farmer|dealer|admin/  三角色管理端页面（含信任承诺录入）
├── components/           AiChat（SSE 流式 + 工具徽章 + 阶段可视化）/ ConsoleLayout / 图表组件
├── composables/          useSpeechInput（Web Speech API 语音提问）
├── api/ store/ router/   axios 封装 / 会话状态 / 路由
└── types/index.ts        全量业务类型定义

mcp/                      veritrace-mcp-server.cjs（零依赖 MCP Server）+ 客户端配置示例

sql/
├── 数据库说明.md                   数据库总说明：14 张表用途与关键字段、导入顺序、数据口径、可选脚本何时用
├── schema.sql                    建表脚本（14 张表，与线上演示库同构）
├── ai_knowledge.sql              RAG 知识库（标准类 102 条）
├── upgrade_ai_evidence.sql       AI 回答来源/版本与投诉查询码字段升级
├── upgrade_trust_consumer.sql    信任者体系表（消费账户/关注/订阅/事件/承诺/履约）
├── trust_promise_seed.sql        演示批次的信任承诺
├── consumer_knowledge_seed.sql   消费场景知识（储存/食用/选购 24 条）
├── demo_trust_scenarios.sql      对比批次、订阅到期、超时工单等演示场景
├── upgrade_trace_chain.sql       流转记录哈希链字段（prev_hash / record_hash，幂等）
└── seed_demo.sql                 演示数据（线上库快照：批次、农户、农事日志、报告、流转哈希链、承诺与投诉，2026-12-15 导出）
```

## 工程质量

| 维度 | 现状 |
| --- | --- |
| 单元测试 | **39 个用例全绿**（`mvn test`）：可信指数六种场景、承诺兑现、哈希链篡改检测/补链/时间平移后重盖章、RAG 阈值与降级、AI 安全注入/越权、鉴权与二维码 |
| 代码规范 | ESLint 9（flat config，vue + typescript-eslint）+ Prettier，`npm run lint` 零 error |
| 持续集成 | GitHub Actions：前端 `npm ci → lint → type-check → build`，后端 `mvn -B test` |
| 前端性能 | Element Plus 组件与样式**按需引入**，ECharts 仅注册用到的 4 种图表 + 5 个组件；第三方按 `vendor-vue / vendor-element / vendor-icons / vendor-echarts` 分包，Tomcat 开启 gzip 响应压缩，构建产物 `static/app/` |
| AI 可度量 | 18 题回归集：工具命中 **94.4%（17/18）**、RAG 相似度 0.58~0.85、引用合规 100%、零编造标准号（详见 `docs/ai-eval.md`） |
| MCP 工具 | `mcp/veritrace-mcp-server.cjs` 零依赖实现，`initialize / tools/list / tools/call` 全通，可被任意 MCP Host 直接挂载 |
| 多模态交互 | 文本 + 图像（视觉模型识别）+ 语音（Web Speech API），三种输入共用同一 Agent 链路 |

## 线上演示（已部署）

系统已部署在公网云主机，无需本地搭建即可体验完整流程：

- **系统入口**：http://47.83.143.75/ （管理员 / 农户 / 经销商三端登录，密码均为 `123456`，账号 `admin` / `farmer01` / `dealer01`）
- **消费者溯源页**：http://47.83.143.75/trace/TZ26D100001 （黄瓜批次，含流转哈希链校验；无需登录）
- **防篡改演示**：管理端「溯源查询」→ 输入 `TZ26D100001` → 查看「流转记录防篡改校验」面板；改一条 `trace_record` 后再次校验即可看到断点定位
- **AI 消费助手**：溯源页点击「问 AI 助手」，真实通义千问模型 + RAG 知识库检索，回答内可见工具调用与知识出处
- 运行环境：阿里云 ECS（中国香港，免备案）/ Nginx 80 → Spring Boot 8081 / MySQL 8.0，systemd 托管
- 演示数据口径（种子库 `sql/seed_demo.sql` 导入后）：45 个批次、45 个可查溯源码、84 条流转记录、42 份检测报告、224 条农事日志、126 条知识库、17 起来源可查的消费投诉；扫码日志随演示访问持续累积，线上累计次数见管理端扫码统计面板

## 快速启动

### 1. 初始化数据库

```bash
# 建表（14 张，与线上演示库同构）
mysql -uroot -p123456 < sql/schema.sql
# 导入演示数据（与线上完全一致：45 批次 / 45 溯源码 / 84 条流转 / 42 份报告 / 126 条知识库 / 17 起投诉）
mysql -uroot -p123456 nongyeplus < sql/seed_demo.sql
```

`schema.sql` 与 `seed_demo.sql` 均由线上演示库（`47.83.143.75`）在 2026-12-15 导出，导入即可复现演示环境，
`trace_record` 的 `prev_hash` / `record_hash` 已按服务端规则算好，无需再补链。

若你是从旧版本库升级，仍可按序执行历史升级脚本（均幂等）：

```bash
mysql -uroot -p123456 nongyeplus < sql/upgrade_ai_evidence.sql
mysql -uroot -p123456 nongyeplus < sql/upgrade_trust_consumer.sql
mysql -uroot -p123456 nongyeplus < sql/upgrade_trace_chain.sql
```

历史流转记录上链（也可在管理端「溯源查询」点按钮）：

```bash
curl -X POST -H "X-Auth-Token: <admin token>" "http://localhost:8080/api/admin/trace/chain-backfill?batchId=50"
```

### 2. 启动后端

```bash
export AI_API_KEY=sk-xxxx        # Windows: $env:AI_API_KEY='sk-xxxx'
mvn spring-boot:run
# 指定端口：mvn '-Dspring-boot.run.arguments=--server.port=8081' spring-boot:run
```

未配置 `AI_API_KEY` 时 AI 能力自动降级为规则文案，页面其余功能不受影响。

### 3. 构建前端（修改前端源码后必须执行）

```bash
cd frontend
npm install
npm run type-check     # vue-tsc strict，要求零错误
npm run build          # 输出到 src/main/resources/static/app/
```

## 演示路径

| 角色 | 地址 | 账号 |
|---|---|---|
| 管理员 | `/app/login` | admin / 123456 |
| 农户 | `/app/login` | farmer01 / 123456 |
| 经销商 | `/app/login` | dealer01 / 123456 |
| 消费者 | 扫码或 `/app/trace/TZ26D100001` | 无需登录 |

推荐演示顺序：

1. **扫码溯源**：打开 `/app/trace/TZ26D100001` → 看 AI 可信指数（五维 + 证据展开）→ 决策翻译卡（该不该买 / 怎么存）→ 信任承诺兑现 → 生成 AI 体检报告
2. **信任者注册**：访问 `/app/invite/admin` → 手机号 + 昵称注册 → 自动进入信任者首页
3. **消费助手**：首页点"助手一句话"或溯源页点"问 AI 助手" → 提问"我常买什么菜""上次那个西红柿怎么样"，观察工具调用徽章与流式回答；也可点 🎤 直接**语音提问**（如"这批黄瓜安全吗"），或点 📷 上传照片提问
4. **承诺闭环**：农户端登录 → 侧边栏「信任承诺」新增一条承诺 → 回溯源页看到承诺与兑现判定
5. **售后 SLA**：提交投诉 → 投诉查询页查看倒计时 → 管理员端工单超时后标红升级

## MCP 工具接入（AI 与外部数据源集成）

除了站内 AI 助手，溯源能力还以 **MCP（Model Context Protocol）Server** 形式对外开放，
任何兼容 MCP 的 AI 客户端（Claude Desktop、Cline 等）都能直接调用真实溯源数据。

- 实现文件：`mcp/veritrace-mcp-server.cjs`（零依赖，stdio + JSON-RPC 2.0）
- 暴露工具：
  - `query_trace`：按溯源码查询批次信息、五维可信指数与逐项证据、承诺兑现、哈希链校验
  - `ask_veritrace`：向站内 AI 助手提问（自动触发农事/检测/流转/知识库检索）
- 后端地址由环境变量 `VERITRACE_BASE_URL` 指定，默认 `http://localhost:8080`

在 Claude Desktop 中使用：把 `mcp/claude_desktop_config.example.json` 的内容合并到
`claude_desktop_config.json`（`args` 里改成你本机的绝对路径），重启客户端即可在对话中直接说
"帮我查一下溯源码 TZ26D100001 是否可信"。

命令行自测（无需 MCP 客户端）：

```bash
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
  | node mcp/veritrace-mcp-server.cjs
```

## 关键设计说明

- **可信指数用规则不用大模型**：可复核、可追责，答辩时能逐项指出证据来源
- **AI 回答必须可核验**：服务端先预取批次/农事/检测/流转/知识库数据再回答，出口过内容安全过滤，未命中知识时提示以包装标签或检测报告原文为准
- **两条 AI 路径融合**：图片先经视觉模型识别，识别结果拼入问题再交给 Agent，而非直接返回视觉结论
- **权限与数据隔离**：消费者接口未注册时返回业务错误而非 401（避免公开页被强制跳登录）；农户只能操作自己名下批次；经销商只能看到经手批次
- **软删除与事务**：查询统一过滤 `deleted=0`，多步写操作加 `@Transactional`

## 团队信息

- 参赛院校：哈尔滨信息工程学院
- 队伍名称：熬夜敢死队plus

| 角色 | 姓名 | 分工 |
|---|---|---|
| 队长 | 程俊 | 前端页面、交互演示与演讲视频 |
| 队员 | 华天瑞 | 后端接口、数据库与 Git 仓库 |
| 指导教师 | 满国晶 | 项目指导 |

## 文档

- 参赛技术文档：`docs/安溯知源-参赛技术文档.pdf`（可编辑源文件 `docs/安溯知源-参赛技术文档.docx`）
- 环境配置与部署说明：`docs/环境配置与部署说明.md`
- 依赖清单：`docs/依赖清单.md`
- 环境变量模板：`.env.example`
- MCP 客户端配置示例：`mcp/claude_desktop_config.example.json`
- AI 可度量评测报告：`docs/ai-eval.md`（原始数据 `docs/ai-eval-run.json`，复现脚本 `scripts/ai_eval.cjs`）
- 限流验证脚本：`scripts/check_rate_limit.cjs`
- 演示数据：`sql/seed_demo.sql` 为线上库快照；`scripts/gen_seed_demo.cjs` 为早期生成器，保留仅作参考
