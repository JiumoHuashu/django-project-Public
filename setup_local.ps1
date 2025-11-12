# 本地运行环境设置脚本
Write-Host "=== 电影推荐系统 - 本地运行环境设置 ===" -ForegroundColor Green
Write-Host ""

# 检查 Python
Write-Host "步骤 1: 检查 Python 环境..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✓ $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ 未找到 Python，请先安装 Python 3.11+" -ForegroundColor Red
    Write-Host "下载地址: https://www.python.org/downloads/" -ForegroundColor Cyan
    exit 1
}

# 检查 pip
Write-Host "`n步骤 2: 检查 pip..." -ForegroundColor Yellow
try {
    $pipVersion = pip --version 2>&1
    Write-Host "✓ $pipVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ 未找到 pip" -ForegroundColor Red
    exit 1
}

# 检查 PostgreSQL
Write-Host "`n步骤 3: 检查 PostgreSQL..." -ForegroundColor Yellow
$pgService = Get-Service -Name "postgresql*" -ErrorAction SilentlyContinue
if ($pgService) {
    Write-Host "✓ PostgreSQL 服务已安装" -ForegroundColor Green
    Write-Host "  服务状态: $($pgService.Status)" -ForegroundColor Cyan
} else {
    Write-Host "⚠ 未找到 PostgreSQL 服务" -ForegroundColor Yellow
    Write-Host "  请安装 PostgreSQL 13+: https://www.postgresql.org/download/windows/" -ForegroundColor Cyan
}

# 安装 Python 依赖
Write-Host "`n步骤 4: 安装 Python 依赖..." -ForegroundColor Yellow
Set-Location "movie_project"

# 使用国内镜像源安装
Write-Host "使用清华镜像源安装依赖..." -ForegroundColor Cyan
pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Python 依赖安装完成" -ForegroundColor Green
} else {
    Write-Host "✗ Python 依赖安装失败" -ForegroundColor Red
    Write-Host "尝试使用其他镜像源..." -ForegroundColor Yellow
    pip install -r requirements.txt -i https://pypi.douban.com/simple
}

# 测试数据库连接
Write-Host "`n步骤 5: 测试数据库连接..." -ForegroundColor Yellow
try {
    python -c "import psycopg2; conn = psycopg2.connect(dbname='django_db', user='django_user', password='django_password', host='localhost'); print('✓ 数据库连接成功'); conn.close()" 2>&1
    Write-Host "✓ 数据库连接正常" -ForegroundColor Green
} catch {
    Write-Host "✗ 数据库连接失败" -ForegroundColor Red
    Write-Host "请确保:" -ForegroundColor Yellow
    Write-Host "  1. PostgreSQL 已安装并运行" -ForegroundColor White
    Write-Host "  2. 数据库 django_db 已创建" -ForegroundColor White
    Write-Host "  3. 用户 django_user 已创建，密码为 django_password" -ForegroundColor White
    Write-Host "`n创建数据库和用户的 SQL 命令:" -ForegroundColor Cyan
    Write-Host "  CREATE DATABASE django_db;" -ForegroundColor White
    Write-Host "  CREATE USER django_user WITH PASSWORD 'django_password';" -ForegroundColor White
    Write-Host "  GRANT ALL PRIVILEGES ON DATABASE django_db TO django_user;" -ForegroundColor White
}

# 运行数据库迁移
Write-Host "`n步骤 6: 运行数据库迁移..." -ForegroundColor Yellow
python manage.py migrate
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ 数据库迁移完成" -ForegroundColor Green
} else {
    Write-Host "✗ 数据库迁移失败" -ForegroundColor Red
}

# 创建推荐表
Write-Host "`n步骤 7: 创建推荐表..." -ForegroundColor Yellow
python manage.py create_recommendation_table
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ 推荐表创建完成" -ForegroundColor Green
} else {
    Write-Host "⚠ 推荐表可能已存在" -ForegroundColor Yellow
}

# 生成示例数据
Write-Host "`n步骤 8: 生成示例数据..." -ForegroundColor Yellow
python scripts/generate_sample_data.py
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ 示例数据生成完成" -ForegroundColor Green
} else {
    Write-Host "⚠ 示例数据可能已存在" -ForegroundColor Yellow
}

# 总结
Write-Host "`n=== 环境设置完成 ===" -ForegroundColor Green
Write-Host "`n下一步操作:" -ForegroundColor Yellow
Write-Host "1. 启动开发服务器: python manage.py runserver" -ForegroundColor Cyan
Write-Host "2. 访问 Web 应用: http://localhost:8000" -ForegroundColor Cyan
Write-Host "3. 访问管理后台: http://localhost:8000/admin" -ForegroundColor Cyan
Write-Host "`n示例用户账号:" -ForegroundColor Yellow
Write-Host "  用户名: user_1 到 user_5" -ForegroundColor Cyan
Write-Host "  密码: test123" -ForegroundColor Cyan
Write-Host "`n或者运行快速启动脚本: .\快速启动-本地运行.bat" -ForegroundColor Cyan

Set-Location ..

