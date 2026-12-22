# 如果需要用 cicd ，请设置环境变量：
# variables:
#     DOCKER_BUILDKIT: 1

# 使用 node:22-slim 作为基础镜像，指定平台以支持多架构构建
FROM --platform=$BUILDPLATFORM node:22-slim AS base

# 设置 NPM 缓存目录，加速构建
ENV NPM_HOME="/npm"
ENV PATH="$NPM_HOME:$PATH"

# 启用 corepack 以管理包管理器版本
RUN corepack enable

# 设置工作目录
WORKDIR /app

# 复制 package.json 和 package-lock.json (或 pnpm-lock.yaml/yarn.lock)
# 先复制依赖定义文件，利用 Docker 缓存层
COPY package*.json ./

# 安装所有依赖（包括 devDependencies，因为构建时需要）
# 使用 --mount=type=cache 缓存 npm store，加速后续构建
RUN --mount=type=cache,id=npm,target=/npm/store \
    npm install

# 复制源代码
COPY . .

# 构建阶段
FROM base AS build

# 执行构建命令
# 注意：确保 package.json 中的 "build" 脚本输出到 dist 目录
RUN npm run build

# 生产阶段：使用 nginx:alpine
FROM nginx:alpine


# 拷贝自定义 Nginx 配置
# 假设本地项目根目录下有 nginx/conf.d/my.conf
# 如果配置文件在源码中，也可以从 build 阶段拷贝，但直接 COPY 更清晰
COPY --from=base  /app/.docker-compose/nginx/conf.d/my.conf /etc/nginx/conf.d/my.conf

# 从 build 阶段拷贝构建产物
# 注意：这里假设构建输出目录是 /app/dist
COPY --from=build /app/dist /usr/share/nginx/html

# 可选：列出文件以验证拷贝成功（调试用，生产环境可移除）
RUN ls -al /usr/share/nginx/html

# 暴露端口
EXPOSE 8080

# 启动 Nginx
CMD ["nginx", "-g", "daemon off;"]
