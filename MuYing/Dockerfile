# 阶段 1: 依赖安装与构建
FROM --platform=$BUILDPLATFORM node:20-alpine AS builder

WORKDIR /app

# 复制 package.json 和 lock 文件
COPY package*.json ./

# 安装所有依赖（包括 devDependencies，因为构建时需要）
RUN npm ci

# 复制所有源代码
COPY . .

# 执行生产构建
RUN npm run build

# 阶段 2: 生产环境运行
FROM node:20-alpine AS runner

WORKDIR /app

# 设置环境变量
ENV NODE_ENV production

# 创建 nextjs 用户以提高安全性（可选，但推荐）
# RUN addgroup --system --gid 1001 nodejs
# RUN adduser --system --uid 1001 nextjs

# 复制必要的文件从 builder 阶段
# 1. 复制 public 目录（静态资源）
COPY --from=builder /app/public ./public

# 2. 复制 .next 目录（包含构建后的页面、静态文件等）
COPY --from=builder /app/.next ./.next

# 3. 复制 node_modules（生产环境依赖）
# 注意：这里只复制生产依赖，以减小镜像体积
COPY --from=builder /app/node_modules ./node_modules

# 4. 复制 package.json (用于启动脚本)
COPY --from=builder /app/package.json ./package.json

# 暴露端口
EXPOSE 3000

# 启动命令
# 使用 npm start 或者直接调用 next start
# 建议监听 0.0.0.0 以便 Docker 外部访问
CMD ["npm", "start"]
