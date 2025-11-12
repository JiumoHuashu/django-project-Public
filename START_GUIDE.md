# 启动指南

由于 Docker 环境差异，请按照以下步骤手动启动项目。

## 方案一：使用简化版（推荐，仅 Django + PostgreSQL）

### 步骤 1: 创建 Docker 网络

```powershell
docker network create bigdata_network
```

### 步骤 2: 启动服务

```powershell
docker-compose -f docker-compose.simple.yml up -d --build
```

### 步骤 3: 等待服务启动

等待约 30-60 秒，让 PostgreSQL 和 Django 容器完全启动。

### 步骤 4: 检查服务状态

```powershell
docker-compose -f docker-compose.simple.yml ps
```

### 步骤 5: 初始化数据库

```powershell
# 运行数据库迁移
docker-compose -f docker-compose.simple.yml exec django_app python manage.py migrate

# 创建推荐表
docker-compose -f docker-compose.simple.yml exec django_app python manage.py create_recommendation_table
```

### 步骤 6: 生成示例数据

```powershell
docker-compose -f docker-compose.simple.yml exec django_app python scripts/generate_sample_data.py
```

### 步骤 7: 访问应用

- Web 应用: http://localhost:8000
- 管理后台: http://localhost:8000/admin

### 示例用户账号

- 用户名: user_1, user_2, user_3, user_4, user_5
- 密码: test123

## 方案二：本地运行（不使用 Docker）

### 前置要求

1. Python 3.11+
2. PostgreSQL 13+
3. 安装依赖: `pip install -r movie_project/requirements.txt`

### 步骤 1: 配置数据库

在 `movie_project/movie_project/settings.py` 中配置 PostgreSQL 连接信息。

### 步骤 2: 运行数据库迁移

```bash
cd movie_project
python manage.py migrate
python manage.py create_recommendation_table
```

### 步骤 3: 生成示例数据

```bash
python scripts/generate_sample_data.py
```

### 步骤 4: 启动开发服务器

```bash
python manage.py runserver
```

### 步骤 5: 访问应用

- Web 应用: http://localhost:8000
- 管理后台: http://localhost:8000/admin

## 故障排除

### 问题 1: Docker 容器无法启动

```powershell
# 查看日志
docker-compose -f docker-compose.simple.yml logs

# 查看特定服务日志
docker-compose -f docker-compose.simple.yml logs django_app
docker-compose -f docker-compose.simple.yml logs postgres_db
```

### 问题 2: 数据库连接失败

```powershell
# 检查 PostgreSQL 容器状态
docker-compose -f docker-compose.simple.yml ps postgres_db

# 检查数据库连接
docker-compose -f docker-compose.simple.yml exec postgres_db psql -U django_user -d django_db
```

### 问题 3: Django 迁移失败

```powershell
# 查看 Django 容器日志
docker-compose -f docker-compose.simple.yml logs django_app

# 重新运行迁移
docker-compose -f docker-compose.simple.yml exec django_app python manage.py migrate
```

### 问题 4: 端口被占用

如果 8000 或 5432 端口被占用，可以修改 `docker-compose.simple.yml` 中的端口映射。

## 停止服务

```powershell
docker-compose -f docker-compose.simple.yml down
```

## 清理数据

```powershell
# 停止并删除所有容器和数据卷
docker-compose -f docker-compose.simple.yml down -v
```

## 关于 Spark 和 Hadoop

由于 Spark 和 Hadoop 的 Docker 镜像配置较复杂，建议：

1. **开发阶段**：使用简化版（仅 Django + PostgreSQL）
2. **生产环境**：在本地或服务器上单独安装 Spark 和 Hadoop
3. **推荐算法**：可以在本地运行 Spark 作业，或使用云服务

## 下一步

1. 注册用户账户或使用示例账号登录
2. 浏览电影并评分
3. 运行推荐算法生成个性化推荐（需要配置 Spark）
4. 查看推荐结果

更多详细信息请参阅 [README.md](README.md) 和 [QUICKSTART.md](QUICKSTART.md)

