# Docker 镜像问题修复脚本
Write-Host "=== Docker 镜像问题修复脚本 ===" -ForegroundColor Green

# 步骤 1: 配置 Docker 镜像加速器
Write-Host "`n步骤 1: 配置 Docker 镜像加速器..." -ForegroundColor Yellow

$dockerConfigDir = "$env:USERPROFILE\.docker"
$dockerConfigFile = "$dockerConfigDir\daemon.json"

# 创建 .docker 目录（如果不存在）
if (-not (Test-Path $dockerConfigDir)) {
    New-Item -ItemType Directory -Force -Path $dockerConfigDir | Out-Null
    Write-Host "创建 Docker 配置目录: $dockerConfigDir" -ForegroundColor Green
}

# 读取现有配置
$existingConfig = @{}
if (Test-Path $dockerConfigFile) {
    try {
        $existingConfig = Get-Content $dockerConfigFile | ConvertFrom-Json -AsHashtable
        Write-Host "找到现有 Docker 配置文件" -ForegroundColor Green
    } catch {
        Write-Host "现有配置文件格式错误，将创建新配置" -ForegroundColor Yellow
    }
}

# 配置镜像加速器
$mirrors = @(
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com"
)

if ($existingConfig.ContainsKey("registry-mirrors")) {
    Write-Host "已存在镜像加速器配置，将更新..." -ForegroundColor Yellow
    $existingConfig["registry-mirrors"] = $mirrors
} else {
    $existingConfig["registry-mirrors"] = $mirrors
}

# 保存配置
$existingConfig | ConvertTo-Json -Depth 10 | Out-File -FilePath $dockerConfigFile -Encoding utf8
Write-Host "Docker 镜像加速器配置已保存到: $dockerConfigFile" -ForegroundColor Green
Write-Host "配置的镜像加速器:" -ForegroundColor Cyan
$mirrors | ForEach-Object { Write-Host "  - $_" -ForegroundColor Cyan }

# 步骤 2: 提示重启 Docker
Write-Host "`n步骤 2: 请重启 Docker Desktop" -ForegroundColor Yellow
Write-Host "1. 完全关闭 Docker Desktop" -ForegroundColor White
Write-Host "2. 等待 5 秒" -ForegroundColor White
Write-Host "3. 重新启动 Docker Desktop" -ForegroundColor White
Write-Host "4. 等待 Docker 完全启动（状态栏显示 Docker 正在运行）" -ForegroundColor White

$restart = Read-Host "`n是否已重启 Docker Desktop? (y/n)"
if ($restart -ne "y" -and $restart -ne "Y") {
    Write-Host "请先重启 Docker Desktop，然后重新运行此脚本" -ForegroundColor Red
    exit
}

# 步骤 3: 验证配置
Write-Host "`n步骤 3: 验证 Docker 配置..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

$dockerInfo = docker info 2>&1
if ($dockerInfo -match "Registry Mirrors") {
    Write-Host "✓ Docker 镜像加速器配置成功" -ForegroundColor Green
    $dockerInfo | Select-String "Registry Mirrors" | ForEach-Object { Write-Host $_ -ForegroundColor Cyan }
} else {
    Write-Host "⚠ 无法验证 Docker 配置，请手动检查" -ForegroundColor Yellow
    Write-Host "运行命令: docker info | findstr 'Registry Mirrors'" -ForegroundColor Cyan
}

# 步骤 4: 测试拉取镜像
Write-Host "`n步骤 4: 测试拉取 Python 镜像..." -ForegroundColor Yellow
Write-Host "正在拉取 python:3.11-slim 镜像..." -ForegroundColor White

$pullResult = docker pull python:3.11-slim 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ 镜像拉取成功" -ForegroundColor Green
} else {
    Write-Host "✗ 镜像拉取失败" -ForegroundColor Red
    Write-Host "错误信息:" -ForegroundColor Yellow
    $pullResult | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    Write-Host "`n建议:" -ForegroundColor Yellow
    Write-Host "1. 检查网络连接" -ForegroundColor White
    Write-Host "2. 尝试使用 VPN" -ForegroundColor White
    Write-Host "3. 尝试其他镜像加速器" -ForegroundColor White
    Write-Host "4. 或使用本地运行方案（不使用 Docker）" -ForegroundColor White
}

# 步骤 5: 查看本地镜像
Write-Host "`n步骤 5: 查看本地 Python 镜像..." -ForegroundColor Yellow
docker images | Select-String "python"

# 总结
Write-Host "`n=== 修复完成 ===" -ForegroundColor Green
Write-Host "`n下一步操作:" -ForegroundColor Yellow
Write-Host "1. 如果镜像拉取成功，运行: docker-compose -f docker-compose.simple.yml build" -ForegroundColor Cyan
Write-Host "2. 然后运行: docker-compose -f docker-compose.simple.yml up -d" -ForegroundColor Cyan
Write-Host "3. 如果仍有问题，请查看 'Docker镜像问题解决方案.md' 获取更多帮助" -ForegroundColor Cyan

