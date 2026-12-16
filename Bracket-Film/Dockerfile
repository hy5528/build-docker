# syntax=docker/dockerfile:1.7

# ==========================================
# 1. 编译 Go 后端服务 (server)
# ==========================================
FROM --platform=$BUILDPLATFORM golang:1.25-alpine AS server-builder

ENV GO111MODULE=on \
    CGO_ENABLED=0 \
    GOOS=linux \
    TZ=Asia/Shanghai

ARG TARGETARCH

WORKDIR /src
COPY server/go.mod server/go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod go mod download

COPY server/ .
RUN --mount=type=cache,target=/root/.cache/go-build GOARCH=$TARGETARCH go build -o /out/main ./cmd/server/...

# ==========================================
# 2. 编译 Next.js 前端应用 (web)
# ==========================================
FROM --platform=$BUILDPLATFORM node:20-alpine AS web-deps
RUN apk add --no-cache libc6-compat
WORKDIR /app
COPY web/package.json web/package-lock.json* ./
RUN --mount=type=cache,target=/root/.npm npm install

FROM --platform=$BUILDPLATFORM node:20-alpine AS web-builder
WORKDIR /app
COPY --from=web-deps /app/node_modules ./node_modules
COPY web/ .
# 兜底：源仓库没有 public 目录时，保证后面 COPY 不失败
RUN mkdir -p public

ENV NEXT_TELEMETRY_DISABLED=1
ARG API_URL=http://127.0.0.1:8080
ENV API_URL=${API_URL}

RUN --mount=type=cache,target=/app/.next/cache npm run build

# ==========================================
# 3. 运行环境 (Runner)：前后端合并为一个运行时镜像
# ==========================================
FROM node:20-alpine AS runner

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    TZ=Asia/Shanghai \
    HOSTNAME=0.0.0.0 \
    PORT=3000 \
    LISTENER_PORT=8080

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

# 后端：Go 可执行文件
COPY --from=server-builder /out/main /app/server/main
RUN chmod +x /app/server/main

# 前端：standalone 产物 + 静态资源 + public
COPY --from=web-builder /app/public /app/web/public
COPY --from=web-builder /app/.next/standalone /app/web/
COPY --from=web-builder /app/.next/static /app/web/.next/static

# 统一启动脚本：后台拉起 Go，前台交给 Next.js
COPY <<'EOF' /app/start.sh
#!/bin/sh
set -e

# 1) 后台启动 Go 后端
/app/server/main &

# 2) 可选：等后端端口就绪（无 nc 时直接跳过，不阻塞启动）
if command -v nc >/dev/null 2>&1; then
  i=0
  while [ "$i" -lt 30 ]; do
    nc -z 127.0.0.1 "$LISTENER_PORT" 2>/dev/null && break
    i=$((i + 1))
    sleep 1
  done
fi

# 3) 前台启动 Next.js，使其成为容器 PID 1
cd /app/web
exec node server.js
EOF
RUN chmod +x /app/start.sh

EXPOSE 3000

CMD ["/app/start.sh"]
