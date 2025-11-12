# 服务状态检查脚本
Write-Host "=== 电影推荐系统服务状态检查 ===" -ForegroundColor Green

# 检查容器状态
Write-Host "`n1. Docker Compose 容器状态：" -ForegroundColor Yellow
docker-compose -f docker-compose.simple.yml ps

# 检查 Docker 容器
Write-Host "`n2. Docker 容器列表：" -ForegroundColor Yellow
$containers = docker ps --filter "name=django_app" --filter "name=postgres_db" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
if ($containers) {
    Write-Host $containers -ForegroundColor Green
} else {
    Write-Host "没有运行中的容器" -ForegroundColor Red
    Write-Host "提示：运行 'docker-compose -f docker-compose.simple.yml up -d --build' 启动服务" -ForegroundColor Yellow
}

# 检查所有容器（包括已停止的）
Write-Host "`n3. 所有容器（包括已停止）：" -ForegroundColor Yellow
docker-compose -f docker-compose.simple.yml ps -a

# 检查端口
Write-Host "`n4. 端口检查：" -ForegroundColor Yellow
$port8000 = netstat -ano | findstr ":8000"
$port5432 = netstat -ano | findstr ":5432"

if ($port8000) {
    Write-Host "✓ 端口 8000 已被占用（Django 可能正在运行）" -ForegroundColor Green
} else {
    Write-Host "✗ 端口 8000 未被占用（Django 未运行）" -ForegroundColor Red
}

if ($port5432) {
    Write-Host "✓ 端口 5432 已被占用（PostgreSQL 可能正在运行）" -ForegroundColor Green
} else {
    Write-Host "✗ 端口 5432 未被占用（PostgreSQL 未运行）" -ForegroundColor Red
}

# 检查网络
Write-Host "`n5. Docker 网络检查：" -ForegroundColor Yellow
$network = docker network ls | findstr "bigdata_network"
if ($network) {
    Write-Host "✓ bigdata_network 网络存在" -ForegroundColor Green
} else {
    Write-Host "✗ bigdata_network 网络不存在" -ForegroundColor Red
    Write-Host "提示：运行 'docker network create bigdata_network' 创建网络" -ForegroundColor Yellow
}

# 检查服务健康状态
Write-Host "`n6. 服务健康检查：" -ForegroundColor Yellow
$djangoStatus = docker-compose -f docker-compose.simple.yml ps django_app 2>&1 | Select-String "Up"
$postgresStatus = docker-compose -f docker-compose.simple.yml ps postgres_db 2>&1 | Select-String "Up"

if ($djangoStatus) {
    Write-Host "✓ Django 服务正在运行" -ForegroundColor Green
    Write-Host "  访问: http://localhost:8000" -ForegroundColor Cyan
} else {
    Write-Host "✗ Django 服务未运行" -ForegroundColor Red
}

if ($postgresStatus) {
    Write-Host "✓ PostgreSQL 服务正在运行" -ForegroundColor Green
} else {
    Write-Host "✗ PostgreSQL 服务未运行" -ForegroundColor Red
}

# 总结
Write-Host "`n=== 检查完成 ===" -ForegroundColor Green
if ($djangoStatus -and $postgresStatus) {
    Write-Host "✓ 所有服务运行正常！" -ForegroundColor Green
    Write-Host "`n下一步操作：" -ForegroundColor Yellow
    Write-Host "1. 访问 http://localhost:8000 查看 Web 应用" -ForegroundColor Cyan
    Write-Host "2. 访问 http://localhost:8000/admin 查看管理后台" -ForegroundColor Cyan
    Write-Host "3. 运行数据库迁移: docker-compose -f docker-compose.simple.yml exec django_app python manage.py migrate" -ForegroundColor Cyan
} else {
    Write-Host "✗ 服务未完全启动" -ForegroundColor Red
    Write-Host "`n启动服务命令：" -ForegroundColor Yellow
    Write-Host "docker-compose -f docker-compose.simple.yml up -d --build" -ForegroundColor Cyan
    Write-Host "`n查看日志命令：" -ForegroundColor Yellow
    Write-Host "docker-compose -f docker-compose.simple.yml logs" -ForegroundColor Cyan
}

