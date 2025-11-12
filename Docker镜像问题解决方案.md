# Docker 镜像拉取问题解决方案

## 错误信息

```
internal
load metadata for docker.io/library/python:3.11-slim
```

这个错误表示 Docker 无法从 Docker Hub 拉取 Python 镜像的元数据。

## 原因分析

1. **网络连接问题**：无法访问 Docker Hub (docker.io)
2. **镜像仓库访问限制**：在中国大陆访问 Docker Hub 可能较慢或不稳定
3. **DNS 解析问题**：无法正确解析 docker.io 域名
4. **防火墙/代理问题**：网络防火墙或代理设置阻止了访问

## 解决方案

### 方案一：配置 Docker 镜像加速器（推荐，适用于中国用户）

#### 1. 配置 Docker Desktop 镜像加速器

**Windows Docker Desktop：**

1. 打开 Docker Desktop
2. 点击设置（Settings）
3. 选择 Docker Engine
4. 在 JSON 配置中添加以下内容：

```json
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com"
  ]
}
```

5. 点击 "Apply & Restart"

#### 2. 手动配置 daemon.json（如果 Docker Desktop 方法不起作用）

1. 创建或编辑文件：`C:\Users\你的用户名\.docker\daemon.json`

2. 添加以下内容：

```json
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com",
    "https://dockerhub.azk8s.cn"
  ]
}
```

3. 重启 Docker Desktop

#### 3. 验证配置

```powershell
docker info | findstr "Registry Mirrors"
```

应该能看到配置的镜像加速器地址。

### 方案二：使用国内镜像源

修改 `movie_project/Dockerfile`，使用国内镜像源：

```dockerfile
# 使用阿里云镜像源
FROM registry.cn-hangzhou.aliyuncs.com/acs/python:3.11-slim

# 或者使用腾讯云镜像源
# FROM ccr.ccs.tencentyun.com/library/python:3.11-slim
```

### 方案三：手动拉取镜像

```powershell
# 尝试从不同源拉取镜像
docker pull python:3.11-slim

# 如果失败，尝试使用镜像加速器
docker pull docker.mirrors.ustc.edu.cn/library/python:3.11-slim

# 或者使用阿里云镜像
docker pull registry.cn-hangzhou.aliyuncs.com/acs/python:3.11-slim
```

### 方案四：使用代理

如果有代理服务器，可以配置 Docker 使用代理：

1. 在 Docker Desktop 设置中配置代理
2. 或者设置环境变量：

```powershell
$env:HTTP_PROXY="http://proxy.example.com:8080"
$env:HTTPS_PROXY="http://proxy.example.com:8080"
```

### 方案五：使用预构建的镜像

如果无法拉取镜像，可以：

1. 使用其他已安装的 Python 镜像
2. 或者从其他源导入镜像文件

## 快速修复步骤

### 步骤 1: 配置镜像加速器

```powershell
# 创建 Docker 配置目录（如果不存在）
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.docker"

# 创建或更新 daemon.json
@"
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com"
  ]
}
"@ | Out-File -FilePath "$env:USERPROFILE\.docker\daemon.json" -Encoding utf8
```

### 步骤 2: 重启 Docker Desktop

1. 完全关闭 Docker Desktop
2. 重新启动 Docker Desktop
3. 等待 Docker 完全启动

### 步骤 3: 验证配置

```powershell
docker info | Select-String "Registry Mirrors"
```

### 步骤 4: 尝试拉取镜像

```powershell
docker pull python:3.11-slim
```

### 步骤 5: 重新构建

```powershell
docker-compose -f docker-compose.simple.yml build --no-cache
docker-compose -f docker-compose.simple.yml up -d
```

## 替代方案：使用更稳定的基础镜像

如果 Python 3.11-slim 镜像有问题，可以尝试：

### 方案 A: 使用 Python 3.10

修改 `movie_project/Dockerfile`：

```dockerfile
FROM python:3.10-slim
```

### 方案 B: 使用 Alpine 版本

```dockerfile
FROM python:3.11-alpine
```

### 方案 C: 使用 Ubuntu 基础镜像

```dockerfile
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y python3.11 python3-pip
```

## 测试网络连接

```powershell
# 测试 Docker Hub 连接
Test-NetConnection registry-1.docker.io -Port 443

# 测试镜像加速器连接
Test-NetConnection docker.mirrors.ustc.edu.cn -Port 443
```

## 完整故障排除流程

1. **检查 Docker 状态**
   ```powershell
   docker version
   docker info
   ```

2. **检查网络连接**
   ```powershell
   ping docker.io
   ping docker.mirrors.ustc.edu.cn
   ```

3. **清除 Docker 缓存**
   ```powershell
   docker system prune -a
   ```

4. **重新拉取镜像**
   ```powershell
   docker pull python:3.11-slim
   ```

5. **重新构建**
   ```powershell
   docker-compose -f docker-compose.simple.yml build --no-cache
   ```

## 如果所有方法都失败

### 方案：本地运行（不使用 Docker）

1. 安装 Python 3.11
2. 安装 PostgreSQL
3. 直接运行 Django 项目

详见 `START_GUIDE.md` 中的"方案二：本地运行"部分。

## 推荐的镜像加速器列表

- 中科大镜像：https://docker.mirrors.ustc.edu.cn
- 网易镜像：https://hub-mirror.c.163.com
- 百度云镜像：https://mirror.baidubce.com
- 阿里云镜像：需要登录阿里云账号获取专属地址
- 腾讯云镜像：https://mirror.ccs.tencentyun.com

## 验证修复

修复后，运行以下命令验证：

```powershell
# 1. 检查镜像加速器配置
docker info | Select-String "Registry Mirrors"

# 2. 尝试拉取镜像
docker pull python:3.11-slim

# 3. 查看本地镜像
docker images | findstr python

# 4. 重新构建
docker-compose -f docker-compose.simple.yml build

# 5. 启动服务
docker-compose -f docker-compose.simple.yml up -d
```

## 常见问题

### Q: 配置镜像加速器后仍然无法拉取？

A: 尝试：
1. 完全重启 Docker Desktop
2. 清除 Docker 缓存：`docker system prune -a`
3. 尝试不同的镜像加速器
4. 检查防火墙设置

### Q: 可以使用 VPN 吗？

A: 可以，配置 Docker 使用系统代理，或者设置环境变量。

### Q: 镜像加速器安全吗？

A: 官方镜像加速器是安全的，但建议使用知名的镜像加速器（如中科大、网易等）。

## 联系支持

如果问题仍然存在，请提供：
1. Docker 版本信息：`docker version`
2. 网络测试结果：`Test-NetConnection registry-1.docker.io -Port 443`
3. Docker 配置：`docker info`
4. 错误日志：`docker-compose -f docker-compose.simple.yml build` 的完整输出

