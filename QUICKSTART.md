# 快速启动指南

## 前置要求

1. 安装 Docker 和 Docker Compose
2. 下载 MovieLens 数据集（可选，用于测试）

## 步骤 1: 创建 Docker 网络

```bash
docker network create bigdata_network
```

## 步骤 2: 启动所有服务

```bash
docker-compose up -d
```

这将启动以下服务：
- PostgreSQL 数据库
- Hadoop NameNode 和 DataNode
- Spark Master 和 Worker
- Django Web 应用

## 步骤 3: 等待服务就绪

等待所有服务启动完成（大约 1-2 分钟）：

```bash
docker-compose ps
```

## 步骤 4: 初始化数据库

```bash
# 进入 Django 容器
docker-compose exec django_app bash

# 运行数据库迁移
python manage.py migrate

# 创建推荐表
python manage.py create_recommendation_table

# 创建超级用户（可选）
python manage.py createsuperuser
```

## 步骤 5: 导入数据（可选）

### 方式一：使用示例数据

如果您有 MovieLens 数据集：

```bash
# 在 Django 容器中
python scripts/import_data.py --movies /path/to/movies.csv --ratings /path/to/ratings.csv
```

### 方式二：手动添加数据

1. 访问 http://localhost:8000/admin
2. 使用超级用户登录
3. 在管理后台添加电影和评分

## 步骤 6: 运行推荐算法

```bash
# 进入 Spark Master 容器
docker-compose exec spark-master bash

# 提交推荐作业
/spark/bin/spark-submit \
    --master spark://spark-master:7077 \
    --packages org.postgresql:postgresql:42.5.0 \
    --driver-memory 2g \
    --executor-memory 2g \
    /app/scripts/spark_recommendation.py
```

注意：Spark 脚本需要在容器中可以访问到 PostgreSQL。您可能需要将脚本复制到 Spark 容器中，或者通过卷挂载。

## 步骤 7: 访问应用

- Web 应用: http://localhost:8000
- Django 管理后台: http://localhost:8000/admin
- Spark Master UI: http://localhost:8080
- HDFS NameNode UI: http://localhost:9870

## 故障排除

### 问题 1: 无法连接数据库

```bash
# 检查 PostgreSQL 容器状态
docker-compose logs postgres_db

# 检查数据库连接
docker-compose exec postgres_db psql -U django_user -d django_db
```

### 问题 2: Django 容器无法启动

```bash
# 查看日志
docker-compose logs django_app

# 检查数据库迁移
docker-compose exec django_app python manage.py migrate
```

### 问题 3: Spark 作业失败

```bash
# 检查 Spark Master 状态
docker-compose logs spark-master

# 检查 Spark Worker 状态
docker-compose logs spark-worker-1

# 访问 Spark UI: http://localhost:8080
```

## 停止服务

```bash
docker-compose down
```

## 清理数据

```bash
# 停止并删除所有容器和数据卷
docker-compose down -v
```

## 下一步

1. 注册用户账户
2. 浏览电影并评分
3. 运行推荐算法生成个性化推荐
4. 查看推荐结果

更多详细信息请参阅 [README.md](README.md)

