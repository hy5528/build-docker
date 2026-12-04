FROM node:22-alpine AS base

WORKDIR /app

# Alpine 默认不包含 corepack 所需的某些依赖，或者需要确保 corepack 可用
# 在较新的 Node 22 Alpine 镜像中，corepack 通常已预装，但需确认权限
RUN corepack enable

FROM base AS deps

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
# Alpine 环境下 pnpm install 通常更快，因为文件系统开销小
RUN pnpm install --frozen-lockfile

FROM base AS builder
RUN apk add --no-cache python3 make g++

COPY --from=deps /app/node_modules ./node_modules
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1
RUN RUN pnpm build --webpack

FROM base AS runner

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3000
ENV HOSTNAME=0.0.0.0

# 复制 standalone 构建产物
COPY --from=builder --chown=node:node /app/.next/standalone ./

# 复制公共静态资源
COPY --from=builder --chown=node:node /app/public ./public

# 复制 Next.js 生成的静态文件 (JS, CSS 等)
COPY --from=builder --chown=node:node /app/.next/static ./.next/static

# 创建数据目录并设置权限
RUN mkdir -p /app/data && chown node:node /app/data

USER node
EXPOSE 3000

CMD ["node", "server.js"]
