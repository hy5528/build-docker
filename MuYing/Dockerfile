# syntax=docker/dockerfile:1.7

########################################
# 阶段 1：安装依赖（单独成层，依赖不变则命中缓存）
########################################
FROM --platform=$BUILDPLATFORM node:20-alpine AS deps
WORKDIR /app
# 部分原生依赖（sharp 等）在 musl 下需要 glibc 兼容层，用不到可删掉这行
RUN apk add --no-cache libc6-compat
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci --no-audit --no-fund

########################################
# 阶段 2：构建
########################################
FROM --platform=$BUILDPLATFORM node:20-alpine AS builder
RUN apk add --no-cache python3 make g++
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1
# 需要内联进前端的变量在此注入，不要依赖被 .dockerignore 排除的 .env 文件
# ARG NEXT_PUBLIC_API_BASE
# ENV NEXT_PUBLIC_API_BASE=$NEXT_PUBLIC_API_BASE
RUN npm run build
# 兜底：源码没有 public 目录时也建一个空目录，避免下阶段 COPY 失败
RUN mkdir -p public

########################################
# 阶段 3：运行（目标平台，最小镜像）
########################################
FROM node:20-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    PORT=3000 \
    HOSTNAME=0.0.0.0

# 非 root 用户
RUN addgroup -S -g 1001 nodejs && adduser -S -u 1001 -G nodejs nextjs

# standalone 产物已自带裁剪后的 server.js 与其所需依赖
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static
COPY --from=builder --chown=nextjs:nodejs /app/public ./public

USER nextjs
EXPOSE 3000


CMD ["node", "server.js"]
