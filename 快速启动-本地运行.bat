@echo off
chcp 65001 >nul
echo ========================================
echo 电影推荐系统 - 本地运行启动脚本
echo ========================================
echo.

cd /d "%~dp0movie_project"

echo [1/6] 检查 Python 环境...
python --version
if errorlevel 1 (
    echo 错误: 未找到 Python，请先安装 Python 3.11+
    pause
    exit /b 1
)
echo ✓ Python 环境正常
echo.

echo [2/6] 检查 PostgreSQL 连接...
python -c "import psycopg2; psycopg2.connect(dbname='django_db', user='django_user', password='django_password', host='localhost')" 2>nul
if errorlevel 1 (
    echo 警告: 无法连接到 PostgreSQL
    echo 请确保:
    echo   1. PostgreSQL 已安装并运行
    echo   2. 数据库 django_db 已创建
    echo   3. 用户 django_user 已创建
    echo   4. 密码为 django_password
    echo.
    echo 继续运行可能会失败，按任意键继续...
    pause
)
echo.

echo [3/6] 运行数据库迁移...
python manage.py migrate
if errorlevel 1 (
    echo 错误: 数据库迁移失败
    pause
    exit /b 1
)
echo ✓ 数据库迁移完成
echo.

echo [4/6] 创建推荐表...
python manage.py create_recommendation_table
if errorlevel 1 (
    echo 警告: 创建推荐表失败（可能已存在）
)
echo.

echo [5/6] 生成示例数据...
python scripts/generate_sample_data.py
if errorlevel 1 (
    echo 警告: 生成示例数据失败（可能已存在）
)
echo.

echo [6/6] 启动开发服务器...
echo.
echo ========================================
echo 服务启动中...
echo ========================================
echo Web 应用: http://localhost:8000
echo 管理后台: http://localhost:8000/admin
echo.
echo 示例用户: user_1 到 user_5
echo 密码: test123
echo.
echo 按 Ctrl+C 停止服务器
echo ========================================
echo.

python manage.py runserver

pause

