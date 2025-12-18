# Docker Auto Build

这是一个用于自动构建Docker镜像并推送到Docker Hub的开源项目。

## 功能

- 自动构建Docker镜像
- 推送镜像到Docker Hub
- 支持多架构构建（AMD64和ARM64）
- 基于GitHub Actions实现CI/CD

## 使用方法

### 1. Fork本仓库

点击右上角的"Fork"按钮，将本仓库复制到你的GitHub账户下。

### 2. 配置Docker Hub凭证

在你的仓库设置中，添加以下Secrets：

- `DOCKER_USERNAME`: 你的Docker Hub用户名
- `DOCKER_PASSWORD`: 你的Docker Hub访问令牌

在你的仓库设置中，添加以下Variables：
- `IMAGE_NAME`: 你的Docker Hub仓库名（可选，默认使用仓库名 owner/repo）

获取访问令牌的方法：
1. 登录[Docker Hub](https://hub.docker.com)
2. 进入Account Settings > Security
3. 点击"New Access Token"
4. 选择适当的权限并生成令牌

### 3. 修改Dockerfile

根据你的需求修改[Dockerfile](./Dockerfile)，定义你想要构建的镜像。

### 4. 触发构建

推送代码到main分支或创建带有`v`前缀的tag即可自动触发构建流程：

```bash
# 推送更改到main分支
git add .
git commit -m "Update Dockerfile"
git push origin main

# 或者创建新版本
git tag v1.0.0
git push origin v1.0.0
```

## 构建说明

- 当推送到main分支时，会构建并推送带有`latest`标签的镜像
- 当创建版本标签（如`v1.0.0`）时，会构建并推送对应版本的镜像
- 对于Pull Request，只会执行构建验证，不会推送镜像

## 镜像标签规则

构建的镜像会自动打上以下标签：
- `latest` (针对main分支)
- 版本号 (针对git tag)
- git commit SHA
- 日期时间戳

## 技术栈

- GitHub Actions
- Docker Buildx
- Docker Metadata Action