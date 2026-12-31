# 阶段 1: 依赖安装与构建
FROM node:20-alpine AS builder

# 设置工作目录
WORKDIR /app

# 复制 package.json 和 package-lock.json (或 yarn.lock/pnpm-lock.yaml)
# 这样做可以利用 Docker 缓存层，如果依赖没变，就不会重新 npm install
COPY package*.json ./

# 安装依赖
RUN npm ci

# 复制所有源代码
COPY . .

# 执行生产构建
RUN npm run build

# 阶段 2: 生产环境运行
FROM node:20-alpine AS runner

WORKDIR /app

# 设置环境变量，确保 Next.js 以生产模式运行
ENV NODE_ENV production

# 如果需要允许内网代理，可以在这里默认设置，或者在运行时通过 -e 传入
# ENV ALLOW_PRIVATE_PROXY 1

# 复制构建产物从 builder 阶段
# .next/standalone 是 Next.js 推荐的生产输出模式（需在 next.config.js 中开启 output: 'standalone'）
# 如果未开启 standalone，则需要复制 .next, public, node_modules 等
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

# 暴露端口
EXPOSE 3000

# 启动命令
# 注意：根据要求，建议监听 127.0.0.1，但在 Docker 中通常需要监听 0.0.0.0 以便外部访问
# 如果配合 Nginx 反向代理（如部署指南所示），Next.js 可以监听 127.0.0.1 或 0.0.0.0
# 这里使用 0.0.0.0 以确保容器网络可达，Nginx 会处理外部流量转发
CMD ["node", "server.js"]
