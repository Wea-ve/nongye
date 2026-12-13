# ===== 本地一键启动（读取 .env 后启动 Spring Boot） =====
# 用法：右键"使用 PowerShell 运行"，或在本目录执行  .\start-local.ps1
# 说明：Spring Boot 不会自动读取 .env，本脚本把 .env 的键值注入当前进程环境变量，
#      再调用 mvn spring-boot:run，效果等同于 IDEA 里配好 Environment variables。

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$envFile = Join-Path $root '.env'

if (Test-Path $envFile) {
    $loaded = @()
    Get-Content $envFile -Encoding UTF8 | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith('#') -and $line -match '^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
            $name = $matches[1]
            $value = $matches[2].Trim()
            [System.Environment]::SetEnvironmentVariable($name, $value, 'Process')
            $loaded += $name
        }
    }
    Write-Host ("[env] 已从 .env 载入 {0} 项：{1}" -f $loaded.Count, ($loaded -join ', ')) -ForegroundColor Green
    if ($loaded -contains 'AI_API_KEY') {
        Write-Host '[env] AI_API_KEY 已就绪（真实通义千问 + RAG 检索）' -ForegroundColor Green
    } else {
        Write-Host '[env] 警告：未找到 AI_API_KEY，AI 将退化为模板兜底' -ForegroundColor Yellow
    }
} else {
    Write-Host '[env] 未找到 .env，将使用 application.yml 默认值（AI 走模板兜底）' -ForegroundColor Yellow
}

Set-Location $root
$logDir = Join-Path $root 'logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$logFile = Join-Path $logDir 'run-boot.log'
Write-Host ("[log] 运行日志写入 {0}" -f $logFile) -ForegroundColor DarkGray
mvn '-DskipTests' spring-boot:run *>&1 | Tee-Object -FilePath $logFile -Append