# 简化版启动脚本（仅 Django + PostgreSQL）
Write-Host "=== 电影推荐系统启动脚本（简化版） ===" -ForegroundColor Green
Write-Host "注意：此版本仅启动 Django 和 PostgreSQL，Spark 和 Hadoop 需要单独配置" -ForegroundColor Yellow

# 步骤 1: 检查 Docker 网络
Write-Host "`n步骤 1: 检查 Docker 网络..." -ForegroundColor Yellow
$networkExists = docker network ls | Select-String "bigdata_network"
if (-not $networkExists) {
    Write-Host "创建 Docker 网络..." -ForegroundColor Yellow
    docker network create bigdata_network
} else {
    Write-Host "Docker 网络已存在" -ForegroundColor Green
}

# 步骤 2: 启动服务
Write-Host "`n步骤 2: 启动 Docker 服务（Django + PostgreSQL）..." -ForegroundColor Yellow
docker-compose -f docker-compose.simple.yml up -d --build

# 等待服务启动
Write-Host "`n等待服务启动（30秒）..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# 步骤 3: 检查服务状态
Write-Host "`n步骤 3: 检查服务状态..." -ForegroundColor Yellow
docker-compose -f docker-compose.simple.yml ps

# 步骤 4: 初始化数据库
Write-Host "`n步骤 4: 初始化数据库..." -ForegroundColor Yellow
Write-Host "等待 PostgreSQL 就绪..." -ForegroundColor Yellow
$maxRetries = 30
$retryCount = 0
$dbReady = $false

while ($retryCount -lt $maxRetries -and -not $dbReady) {
    $result = docker-compose -f docker-compose.simple.yml exec -T postgres_db pg_isready -U django_user 2>&1
    if ($LASTEXITCODE -eq 0) {
        $dbReady = $true
        Write-Host "PostgreSQL 已就绪" -ForegroundColor Green
    } else {
        $retryCount++
        Write-Host "等待 PostgreSQL... ($retryCount/$maxRetries)" -ForegroundColor Yellow
        Start-Sleep -Seconds 2
    }
}

if (-not $dbReady) {
    Write-Host "PostgreSQL 启动超时，请检查日志" -ForegroundColor Red
    docker-compose -f docker-compose.simple.yml logs postgres_db
    exit 1
}

Write-Host "运行数据库迁移..." -ForegroundColor Yellow
docker-compose -f docker-compose.simple.yml exec -T django_app python manage.py migrate

Write-Host "创建推荐表..." -ForegroundColor Yellow
docker-compose -f docker-compose.simple.yml exec -T django_app python manage.py create_recommendation_table

# 步骤 5: 生成示例数据
Write-Host "`n步骤 5: 生成示例数据..." -ForegroundColor Yellow
docker-compose -f docker-compose.simple.yml exec -T django_app python scripts/generate_sample_data.py

Write-Host "`n=== 启动完成 ===" -ForegroundColor Green
Write-Host "访问以下地址：" -ForegroundColor Cyan
Write-Host "  - Web 应用: http://localhost:8000" -ForegroundColor Cyan
Write-Host "  - 管理后台: http://localhost:8000/admin" -ForegroundColor Cyan
Write-Host "`n示例用户账号：" -ForegroundColor Cyan
Write-Host "  - 用户名: user_1 到 user_5" -ForegroundColor Cyan
Write-Host "  - 密码: test123" -ForegroundColor Cyan

