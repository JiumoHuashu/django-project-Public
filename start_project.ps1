# 电影推荐系统启动脚本
Write-Host "=== 电影推荐系统启动脚本 ===" -ForegroundColor Green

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
Write-Host "`n步骤 2: 启动 Docker 服务..." -ForegroundColor Yellow
docker-compose up -d

# 等待服务启动
Write-Host "`n等待服务启动（30秒）..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# 步骤 3: 检查服务状态
Write-Host "`n步骤 3: 检查服务状态..." -ForegroundColor Yellow
docker-compose ps

# 步骤 4: 初始化数据库
Write-Host "`n步骤 4: 初始化数据库..." -ForegroundColor Yellow
Write-Host "等待 PostgreSQL 就绪..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

Write-Host "运行数据库迁移..." -ForegroundColor Yellow
docker-compose exec -T django_app python manage.py migrate

Write-Host "创建推荐表..." -ForegroundColor Yellow
docker-compose exec -T django_app python manage.py create_recommendation_table

# 步骤 5: 生成示例数据
Write-Host "`n步骤 5: 生成示例数据..." -ForegroundColor Yellow
docker-compose exec -T django_app python scripts/generate_sample_data.py

Write-Host "`n=== 启动完成 ===" -ForegroundColor Green
Write-Host "访问以下地址：" -ForegroundColor Cyan
Write-Host "  - Web 应用: http://localhost:8000" -ForegroundColor Cyan
Write-Host "  - 管理后台: http://localhost:8000/admin" -ForegroundColor Cyan
Write-Host "  - Spark UI: http://localhost:8080" -ForegroundColor Cyan
Write-Host "  - HDFS UI: http://localhost:9870" -ForegroundColor Cyan

