# 启用 BuildKit 以获得更好的缓存支持
# ENV DOCKER_BUILDKIT=1

FROM --platform=$BUILDPLATFORM node:20-alpine AS base
RUN apk add --no-cache python3 make g++


# Alpine 中 pnpm/corepack 可能需要额外配置，但 node:20-alpine 通常已包含 corepack
# 设置 pnpm 存储路径
ENV PNPM_HOME="/npm"
ENV PATH="$PNPM_HOME:$PATH"

# 确保 corepack 可用
RUN corepack enable

# 设置工作目录
WORKDIR /app

# 1. 依赖安装阶段（利用缓存）
# 先复制 package.json 和 lock 文件，以便在依赖未变更时复用缓存层
COPY package.json ./

# 安装所有依赖（构建需要 devDependencies）
# --mount=type=cache 用于加速 pnpm store，id=pnpm 确保跨阶段共享缓存
RUN --mount=type=cache,id=npm,target=/npm/store \
    npm install 

# 2. 构建阶段
# 复制源代码
COPY . .

# 执行构建
RUN npm run build

# 3. 生产阶段
FROM nginx:alpine

# 复制 Nginx 配置文件
# 注意：确保 .docker-compose/nginx/conf.d/my.conf 存在于构建上下文中且未被 .dockerignore 忽略
COPY .docker-compose/nginx/conf.d/my.conf /etc/nginx/conf.d/my.conf

# 从 base 阶段（或专门的 build 阶段）复制构建产物
# 这里直接从 base 阶段复制 dist，因为 base 阶段已经执行了 build
# 如果希望更清晰，可以将上面的 COPY . . 和 RUN pnpm run build 放在一个名为 build 的独立阶段
COPY --from=base /app/dist /usr/share/nginx/html

# 验证文件（可选，生产环境可移除）
RUN ls -al /usr/share/nginx/html

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
