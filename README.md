# PySpark + Hadoop + Django 电影推荐系统

这是一个基于 PySpark、Hadoop 和 Django 的个性化电影推荐系统课程设计项目。

## 项目架构

- **前端**: Django Templates + Bootstrap 5
- **后端**: Django 5.2
- **数据库**: PostgreSQL 13
- **大数据处理**: Apache Spark 3.5.1
- **分布式存储**: Apache Hadoop 3.3.5 (HDFS)
- **推荐算法**: ALS (Alternating Least Squares) 协同过滤

## 功能特性

1. **用户管理**
   - 用户注册和登录
   - 个人资料页面
   - 评分历史查看

2. **电影浏览**
   - 电影列表展示
   - 电影详情页面
   - 电影搜索功能
   - 热门电影推荐
   - 高评分电影展示

3. **评分系统**
   - 用户对电影进行 1-5 星评分
   - 评分统计和展示

4. **个性化推荐**
   - 基于 ALS 协同过滤算法
   - 实时推荐更新
   - 个性化推荐列表

## 项目结构

```
movie_project/
├── movie_project/          # Django 项目配置
│   ├── settings.py        # 项目设置
│   ├── urls.py           # URL 路由配置
│   └── wsgi.py           # WSGI 配置
├── recommender/           # 推荐应用
│   ├── models.py         # 数据模型
│   ├── views.py          # 视图函数
│   ├── admin.py          # 管理后台配置
│   └── templates/        # HTML 模板
├── scripts/              # 脚本目录
│   ├── spark_recommendation.py    # Spark 推荐算法
│   ├── import_data.py             # 数据导入脚本
│   └── create_recommendation_table.py  # 创建推荐表
├── requirements.txt      # Python 依赖
├── Dockerfile           # Docker 镜像配置
└── manage.py           # Django 管理脚本
```

## 环境要求

- Docker & Docker Compose
- Python 3.11+
- PostgreSQL 13+
- Apache Spark 3.5.1+
- Apache Hadoop 3.3.5+

## 快速开始

### 1. 克隆项目

```bash
git clone <repository-url>
cd my_movie_project
```

### 2. 创建 Docker 网络

```bash
docker network create bigdata_network
```

### 3. 启动服务

```bash
docker-compose up -d
```

### 4. 初始化数据库

```bash
# 进入 Django 容器
docker-compose exec django_app bash

# 运行数据库迁移
python manage.py migrate

# 创建推荐表
python scripts/create_recommendation_table.py

# 创建超级用户（可选）
python manage.py createsuperuser
```

### 5. 导入数据

#### 方式一：从本地 CSV 文件导入

```bash
# 下载 MovieLens 数据集
# 从 https://grouplens.org/datasets/movielens/ 下载数据集

# 导入电影数据
python scripts/import_data.py --movies /path/to/movies.csv

# 导入评分数据
python scripts/import_data.py --ratings /path/to/ratings.csv
```

#### 方式二：从 HDFS 导入

```bash
# 首先将数据上传到 HDFS
hdfs dfs -put movies.csv /data/movies.csv
hdfs dfs -put ratings.csv /data/ratings.csv

# 从 HDFS 导入
python scripts/import_data.py --hdfs-movies /data/movies.csv --hdfs-ratings /data/ratings.csv
```

### 6. 运行推荐算法

```bash
# 在 Spark 容器中运行
docker-compose exec spark-master bash

# 提交 Spark 作业
/spark/bin/spark-submit \
    --master spark://spark-master:7077 \
    --packages org.postgresql:postgresql:42.5.0 \
    --driver-memory 2g \
    --executor-memory 2g \
    /app/scripts/spark_recommendation.py
```

或者使用脚本：

```bash
docker-compose exec spark-master bash /app/scripts/run_recommendation.sh
```

### 7. 访问应用

- Web 应用: http://localhost:8000
- Django 管理后台: http://localhost:8000/admin
- Spark Master UI: http://localhost:8080
- HDFS NameNode UI: http://localhost:9870

## 使用说明

### 用户注册和登录

1. 访问 http://localhost:8000
2. 点击"注册"创建新账户
3. 登录后可以浏览电影和评分

### 评分电影

1. 浏览电影列表或搜索电影
2. 点击电影查看详情
3. 在详情页面选择评分（1-5 星）
4. 提交评分

### 查看推荐

1. 登录后点击"推荐"菜单
2. 系统会显示基于您的评分历史的个性化推荐
3. 如果没有推荐，系统会显示热门电影

### 运行推荐算法

推荐算法需要定期运行以更新推荐结果：

```bash
# 每天运行一次推荐算法（可以使用 cron 任务）
docker-compose exec spark-master bash /app/scripts/run_recommendation.sh
```

## 配置说明

### 环境变量

在 `docker-compose.yml` 中可以配置以下环境变量：

- `POSTGRES_HOST`: PostgreSQL 主机地址
- `POSTGRES_PORT`: PostgreSQL 端口
- `POSTGRES_DB`: 数据库名称
- `POSTGRES_USER`: 数据库用户
- `POSTGRES_PASSWORD`: 数据库密码
- `DJANGO_SECRET_KEY`: Django 密钥
- `DJANGO_DEBUG`: Django 调试模式

### Spark 配置

在 `spark_recommendation.py` 中可以调整以下参数：

- `maxIter`: ALS 算法迭代次数（默认 10）
- `regParam`: 正则化参数（默认 0.1）
- `num_recommendations`: 每个用户的推荐数量（默认 20）

## 数据模型

### Movie（电影）

- `id`: 电影 ID（主键）
- `title`: 电影标题
- `genres`: 电影类型

### Rating（评分）

- `user`: 用户（外键）
- `movie`: 电影（外键）
- `rating`: 评分（1-5）
- `timestamp`: 评分时间

### Recommendation（推荐）

- `user_id`: 用户 ID（主键）
- `recommendations`: 推荐列表（JSON 格式）

## 推荐算法

本项目使用 **ALS (Alternating Least Squares)** 协同过滤算法：

1. 从 PostgreSQL 读取用户评分数据
2. 使用 Spark MLlib 训练 ALS 模型
3. 为每个用户生成个性化推荐
4. 将推荐结果写回 PostgreSQL

## 开发指南

### 添加新功能

1. 在 `recommender/models.py` 中添加数据模型
2. 在 `recommender/views.py` 中添加视图函数
3. 在 `movie_project/urls.py` 中添加 URL 路由
4. 创建相应的 HTML 模板

### 运行测试

```bash
python manage.py test
```

### 数据库迁移

```bash
# 创建迁移文件
python manage.py makemigrations

# 应用迁移
python manage.py migrate
```

## 常见问题

### 1. 无法连接数据库

确保 PostgreSQL 容器已启动并且健康检查通过：

```bash
docker-compose ps
docker-compose logs postgres_db
```

### 2. Spark 作业失败

检查 Spark Master 和 Worker 是否正常运行：

```bash
docker-compose ps
docker-compose logs spark-master
docker-compose logs spark-worker-1
```

### 3. 推荐结果为空

确保：
- 已导入足够的评分数据
- 已运行推荐算法
- 用户已有评分记录

## 许可证

本项目仅供学习和课程设计使用。

## 作者

课程设计项目

## 参考资料

- [Django 文档](https://docs.djangoproject.com/)
- [Apache Spark 文档](https://spark.apache.org/docs/latest/)
- [Apache Hadoop 文档](https://hadoop.apache.org/docs/)
- [MovieLens 数据集](https://grouplens.org/datasets/movielens/)
