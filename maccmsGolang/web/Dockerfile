# syntax=docker/dockerfile:1.4

# 启用 BuildKit 以获得更好的缓存支持
# 注意：DOCKER_BUILDKIT=1 通常在构建命令中指定，或在 Docker Desktop 设置中启用
# FROM 指令本身不需要 ENV DOCKER_BUILDKIT=1，但保留注释作为提醒是可以的

FROM --platform=$BUILDPLATFORM node:20-alpine AS base

# 安装必要的构建工具
RUN apk add --no-cache python3 make g++

# 设置工作目录
WORKDIR /app

# 1. 依赖安装阶段（利用缓存）
# 先复制 package.json 和 lock 文件，以便在依赖未变更时复用缓存层
COPY package.json ./
# 如果有 package-lock.json 或 yarn.lock 或 pnpm-lock.yaml，也应在此处复制
# COPY package-lock.json ./ 

# 使用 npm install 并启用缓存挂载
RUN --mount=type=cache,target=/root/.npm \
    npm config set registry https://registry.npmjs.org/ && \
    npm install


# 2. 构建阶段
# 复制源代码
COPY . .

# 执行构建
RUN npm run build

# 3. 生产阶段
FROM nginx:alpine

# 复制 Nginx 配置文件
# 确保 .docker-compose/nginx/conf.d/my.conf 存在于构建上下文中且未被 .dockerignore 忽略
COPY .docker-compose/nginx/conf.d/my.conf /etc/nginx/conf.d/my.conf

# 从 base 阶段复制构建产物
# 注意：这里假设构建输出目录是 dist
COPY --from=base /app/dist /usr/share/nginx/html

# 验证文件（可选，生产环境可移除）
RUN ls -al /usr/share/nginx/html

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
