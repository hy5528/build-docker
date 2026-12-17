# ==========================
# 阶段 1: 构建依赖与安装
# ==========================
# 使用 Node.js 22 Alpine 版本作为基础镜像，体积小且安全
FROM --platform=$BUILDPLATFORM node:22-alpine AS builder

# 设置工作目录
WORKDIR /app

# 安装 pnpm (Alpine 镜像通常不包含 pnpm，需手动安装)
# 使用 corepack 是 Node.js 16+ 推荐的方式，或者直接 npm install -g pnpm
RUN corepack enable && corepack prepare pnpm@latest --activate

# 复制 package.json 和 pnpm-lock.yaml (利用 Docker 缓存层，只有当依赖变化时才重新安装)
COPY package.json pnpm-lock.yaml ./

# 安装所有依赖 (包括 devDependencies，因为可能需要构建步骤)
# --frozen-lockfile 确保安装版本与锁文件严格一致
RUN pnpm install --frozen-lockfile

# 复制源代码
COPY . .

# 如果项目有构建步骤 (如 TypeScript 编译)，在此执行
# RUN pnpm build 
# 注意：ApiPlayer 似乎是直接运行 server.js，若无 build 步骤可跳过此步

# ==========================
# 阶段 2: 生产环境运行
# ==========================
FROM --platform=$BUILDPLATFORM node:22-alpine AS production

# 设置工作目录
WORKDIR /app

# 设置环境变量
ENV NODE_ENV=production
ENV TZ=Asia/Shanghai

# 安装 pnpm (生产环境运行可能需要 pnpm start，或者直接使用 node server.js)
# 如果最终启动命令是 node server.js，则不需要安装 pnpm，只需复制 node_modules
# 这里为了兼容 pnpm start，我们保留 pnpm 或仅复制必要的 node_modules
RUN corepack enable && corepack prepare pnpm@latest --activate

# 从 builder 阶段复制 node_modules 和源代码
# 注意：只复制生产环境需要的依赖可以进一步减小体积，但 ApiPlayer 可能依赖较少，全量复制更简单
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/server.js ./server.js
# 如果还有其他必要文件或目录，继续 COPY
# COPY --from=builder /app/public ./public

# 暴露端口 (假设 server.js 监听 3000 或 8080，请根据实际代码修改)
# ApiPlayer 默认可能使用 3000 或 8080，此处以 3000 为例，请根据实际情况调整
EXPOSE 3000

# 健康检查 (可选)
# HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
#   CMD curl -f http://localhost:3000/ || exit 1

# 启动命令

# 方式二：直接使用 node (更轻量，推荐)
CMD ["node", "server.js"]
