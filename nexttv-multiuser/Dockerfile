# ---- 第 1 阶段：安装依赖 ----
FROM --platform=$BUILDPLATFORM node:22-alpine AS deps

# 启用 corepack 并激活 pnpm（Node20 默认提供 corepack）
RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app


# 仅复制依赖清单，提高构建缓存利用率
COPY package.json yarn.lock* package-lock.json* pnpm-lock.yaml* .npmrc* ./

# 清理任何潜在的缓存并安装所有依赖（包括可选的原生模块）
RUN npm install 

# ---- 第 2 阶段：构建项目 ----
FROM --platform=$BUILDPLATFORM node:22-alpine AS builder
# 安装构建工具以编译原生模块
RUN apk add --no-cache python3 make g++

WORKDIR /app

# 复制package files先，确保依赖版本一致
COPY package.json package-lock.json* ./
# 复制依赖
COPY --from=deps /app/node_modules ./node_modules

# 复制全部源代码
COPY . .

# Define the external constants URL as a build argument
ARG EXTERNAL_CONSTANTS_URL="https://alist.xiaohanys.top/d/cloudflare/constants.js"

# Download constants.js using Node.js script or curl
# Here we use a small Node.js script to mimic the previous Bun logic for consistency
RUN node -e " \
    const url = process.env.EXTERNAL_CONSTANTS_URL; \
    const https = require('https'); \
    const fs = require('fs'); \
    const file = fs.createWriteStream('/app/lib/constants.js'); \
    https.get(url, (response) => { \
        if (response.statusCode !== 200) { \
            throw new Error('Failed to download constants.js: ' + response.statusCode); \
        } \
        response.pipe(file); \
        file.on('finish', () => { \
            file.close(); \
            console.log('constants.js downloaded successfully'); \
        }); \
    }).on('error', (err) => { \
        fs.unlink('/app/lib/constants.js', () => {}); \
        throw err; \
    }); \
"

# Next.js collects completely anonymous telemetry data about general usage.
# Uncomment the following line in case you want to disable telemetry during the build.
# ENV NEXT_TELEMETRY_DISABLED=1

RUN npm run build

# ---- 第 3 阶段：生成运行时镜像 ----
FROM node:22-alpine AS runner

# 安装 CA 证书以支持 HTTPS 请求
RUN apk add --no-cache ca-certificates \
    && rm -rf /var/cache/apk/* \
    && rm -rf /tmp/*

# 创建非 root 用户
RUN addgroup -g 1001 -S nodejs && adduser -u 1001 -S nextjs -G nodejs

WORKDIR /app

# 创建视频缓存目录并设置权限
RUN mkdir -p /app/data && chown -R nextjs:nodejs /app/data
ENV NODE_ENV=production \
    PORT=3000 \
    HOSTNAME="0.0.0.0" \
    DATA_DIR="/app/data"
ENV DOCKER_BUILD=true
# Puppeteer 配置：使用系统安装的 Chromium（已禁用）
# ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true
# ENV PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium-browser

COPY --from=builder /app/public ./public

# Automatically leverage output traces to reduce image size
# https://nextjs.org/docs/advanced-features/output-file-tracing
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

# 切换到非特权用户
USER nextjs

EXPOSE 3000

# 使用自定义启动脚本，先预加载配置再启动服务器
CMD ["node", "server.js"]
