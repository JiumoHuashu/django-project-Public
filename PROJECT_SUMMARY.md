# 项目总结

## 项目概述

这是一个完整的电影推荐系统课程设计项目，整合了 PySpark、Hadoop 和 Django 技术栈。

## 技术栈

### 前端
- **Django Templates**: 服务器端模板渲染
- **Bootstrap 5**: 响应式 UI 框架
- **Bootstrap Icons**: 图标库

### 后端
- **Django 5.2**: Web 框架
- **PostgreSQL 13**: 关系型数据库
- **Django ORM**: 数据库 ORM

### 大数据处理
- **Apache Spark 3.5.1**: 分布式计算框架
- **PySpark**: Spark 的 Python API
- **Spark MLlib**: 机器学习库（ALS 算法）

### 分布式存储
- **Apache Hadoop 3.3.5**: 分布式存储框架
- **HDFS**: Hadoop 分布式文件系统

### 容器化
- **Docker**: 容器化平台
- **Docker Compose**: 多容器应用编排

## 项目结构

```
my_movie_project/
├── docker-compose.yml          # Docker Compose 配置
├── README.md                   # 项目文档
├── QUICKSTART.md              # 快速启动指南
├── PROJECT_SUMMARY.md         # 项目总结（本文件）
└── movie_project/             # Django 项目
    ├── Dockerfile             # Django 容器配置
    ├── requirements.txt       # Python 依赖
    ├── manage.py              # Django 管理脚本
    ├── start.sh               # 启动脚本
    ├── movie_project/         # 项目配置
    │   ├── settings.py        # Django 设置
    │   ├── urls.py           # URL 路由
    │   └── wsgi.py           # WSGI 配置
    ├── recommender/           # 推荐应用
    │   ├── models.py         # 数据模型
    │   ├── views.py          # 视图函数
    │   ├── admin.py          # 管理后台
    │   ├── templates/        # HTML 模板
    │   └── management/       # 管理命令
    └── scripts/              # 脚本目录
        ├── spark_recommendation.py    # Spark 推荐算法
        ├── import_data.py             # 数据导入脚本
        ├── create_recommendation_table.py  # 创建推荐表
        └── generate_sample_data.py    # 生成示例数据
```

## 核心功能

### 1. 用户管理
- ✅ 用户注册和登录
- ✅ 用户个人资料页面
- ✅ 评分历史查看

### 2. 电影浏览
- ✅ 电影列表展示（分页）
- ✅ 电影详情页面
- ✅ 电影搜索功能
- ✅ 热门电影推荐
- ✅ 高评分电影展示
- ✅ 相似电影推荐

### 3. 评分系统
- ✅ 用户对电影进行 1-5 星评分
- ✅ 评分统计和展示
- ✅ 平均评分计算
- ✅ 评分数量统计

### 4. 个性化推荐
- ✅ 基于 ALS 协同过滤算法
- ✅ 从 PostgreSQL 读取评分数据
- ✅ 使用 Spark 训练推荐模型
- ✅ 生成个性化推荐列表
- ✅ 将推荐结果写回 PostgreSQL
- ✅ Django 前端展示推荐结果

## 数据模型

### Movie（电影）
- `id`: 电影 ID（主键，IntegerField）
- `title`: 电影标题（CharField）
- `genres`: 电影类型（CharField）

### Rating（评分）
- `user`: 用户（外键，ForeignKey to User）
- `movie`: 电影（外键，ForeignKey to Movie）
- `rating`: 评分（IntegerField，1-5）
- `timestamp`: 评分时间（DateTimeField，自动添加）

### Recommendation（推荐）
- `user_id`: 用户 ID（主键，IntegerField）
- `recommendations`: 推荐列表（JSONField）

## 推荐算法

### ALS (Alternating Least Squares) 协同过滤

1. **数据读取**: 从 PostgreSQL 读取用户评分数据
2. **数据预处理**: 将数据转换为 Spark DataFrame
3. **模型训练**: 使用 ALS 算法训练推荐模型
4. **模型评估**: 使用 RMSE 评估模型性能
5. **生成推荐**: 为每个用户生成个性化推荐
6. **结果保存**: 将推荐结果写回 PostgreSQL

### 算法参数
- `maxIter`: 最大迭代次数（默认 10）
- `regParam`: 正则化参数（默认 0.1）
- `num_recommendations`: 每个用户的推荐数量（默认 20）

## 部署架构

### Docker 容器
1. **postgres_db**: PostgreSQL 数据库
2. **namenode**: Hadoop NameNode
3. **datanode1**: Hadoop DataNode
4. **spark-master**: Spark Master 节点
5. **spark-worker-1**: Spark Worker 节点
6. **django_app**: Django Web 应用

### 网络
- 所有容器连接到 `bigdata_network` Docker 网络
- 容器之间通过服务名进行通信

### 数据流
1. 用户通过 Django Web 界面评分
2. 评分数据存储到 PostgreSQL
3. Spark 从 PostgreSQL 读取评分数据
4. Spark 训练推荐模型并生成推荐
5. 推荐结果写回 PostgreSQL
6. Django 从 PostgreSQL 读取推荐结果并展示给用户

## 使用流程

### 1. 初始化
```bash
# 创建 Docker 网络
docker network create bigdata_network

# 启动所有服务
docker-compose up -d

# 初始化数据库
docker-compose exec django_app python manage.py migrate
docker-compose exec django_app python manage.py create_recommendation_table
```

### 2. 导入数据
```bash
# 方式一：使用示例数据
docker-compose exec django_app python scripts/generate_sample_data.py

# 方式二：从 CSV 导入
docker-compose exec django_app python scripts/import_data.py --movies /path/to/movies.csv --ratings /path/to/ratings.csv
```

### 3. 运行推荐算法
```bash
# 在 Spark 容器中运行
docker-compose exec spark-master /spark/bin/spark-submit \
    --master spark://spark-master:7077 \
    --packages org.postgresql:postgresql:42.5.0 \
    --driver-memory 2g \
    --executor-memory 2g \
    /app/scripts/spark_recommendation.py
```

### 4. 访问应用
- Web 应用: http://localhost:8000
- 管理后台: http://localhost:8000/admin
- Spark UI: http://localhost:8080
- HDFS UI: http://localhost:9870

## 项目亮点

1. **完整的技术栈**: 整合了 Web 开发、大数据处理和分布式存储
2. **容器化部署**: 使用 Docker 和 Docker Compose 简化部署
3. **个性化推荐**: 基于 ALS 协同过滤算法的个性化推荐
4. **现代化 UI**: 使用 Bootstrap 5 构建美观的响应式界面
5. **完整的文档**: 包含详细的使用说明和项目文档

## 未来改进

1. **实时推荐**: 使用 Spark Streaming 实现实时推荐
2. **更多推荐算法**: 实现基于内容的推荐、混合推荐等
3. **性能优化**: 优化 Spark 作业性能，使用缓存等
4. **用户画像**: 构建用户画像系统
5. **A/B 测试**: 实现推荐算法的 A/B 测试
6. **监控和日志**: 添加系统监控和日志收集
7. **API 接口**: 提供 RESTful API 接口
8. **前端框架**: 使用 Vue.js 或 React 重构前端

## 学习要点

通过本项目，您可以学习到：

1. **Django 开发**: Web 应用开发、ORM 使用、模板系统
2. **大数据处理**: Spark 编程、分布式计算、机器学习
3. **分布式存储**: HDFS 使用、数据导入导出
4. **容器化**: Docker 和 Docker Compose 的使用
5. **推荐系统**: 协同过滤算法、推荐系统设计
6. **系统集成**: 多个系统的集成和协作

## 参考资料

- [Django 文档](https://docs.djangoproject.com/)
- [Apache Spark 文档](https://spark.apache.org/docs/latest/)
- [Apache Hadoop 文档](https://hadoop.apache.org/docs/)
- [MovieLens 数据集](https://grouplens.org/datasets/movielens/)
- [Docker 文档](https://docs.docker.com/)

## 许可证

本项目仅供学习和课程设计使用。

## 作者

课程设计项目
