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
COPY backend/go.mod backend/go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod go mod download

COPY backend/ .
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -ldflags="-w -s" -o  /out/main ./cmd/server/main.go

# ==========================================
# 2. 编译 Next.js 前端应用 (web)
# ==========================================
FROM --platform=$BUILDPLATFORM node:20-alpine AS web-deps
RUN apk add --no-cache libc6-compat
WORKDIR /app
RUN npm install -g pnpm
COPY package.json pnpm-lock.yaml ./
RUN --mount=type=cache,target=/root/.pnpm pnpm install

FROM --platform=$BUILDPLATFORM node:20-alpine AS web-builder
WORKDIR /app
COPY --from=web-deps /app/node_modules ./node_modules
COPY . .
RUN npm install -g pnpm
ENV NEXT_TELEMETRY_DISABLED=1
ARG API_URL=http://127.0.0.1:8080
ENV API_URL=${API_URL}

RUN --mount=type=cache,target=/app/.next/cache pnpm build

# ==========================================
# 3. 运行环境 (Runner): 合并为一个镜像
# ==========================================
FROM node:20-alpine AS runner

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    TZ=Asia/Shanghai \
    PORT=8080 \
    LISTENER_PORT=8080 \
    HOSTNAME="0.0.0.0"

RUN apk add --no-cache ca-certificates tzdata supervisor

WORKDIR /app

# 拷贝 Go 服务二进制文件及迁移工具
COPY --from=server-builder  /out/main /app/server/main
COPY --from=server-builder  /app/out/main/configs  /app/server/main/configs


# 拷贝 Next.js 产物
COPY --from=web-builder /app/public /app/web/public
COPY --from=web-builder /app/.next/standalone /app/web/
COPY --from=web-builder /app/.next/static /app/web/.next/static

# Supervisord 进程配置
COPY supervisord.conf /etc/supervisord.conf

EXPOSE 3000 
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisord.conf"]
