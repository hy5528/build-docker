# 第一阶段：构建阶段
FROM --platform=$BUILDPLATFORM golang:1.25-alpine AS builder

# 设置工作目录
WORKDIR /go/src/github.com/flipped-aurora/gin-vue-admin/server

# 安装构建依赖（如果需要 CGO，否则可省略）
# RUN apk add --no-cache gcc musl-dev

# 复制 go.mod 和 go.sum 以利用缓存
COPY go.mod go.sum ./
RUN go mod download

# 复制源代码
COPY . .

# 编译二进制文件，添加 ldflags 以减小体积
RUN CGO_ENABLED=0 GOOS=linux \
    go build -ldflags="-s -w" -o server .

# 第二阶段：运行阶段
FROM alpine:3.18


# 设置时区环境变量
ENV TZ=Asia/Shanghai

# 安装时区数据，清理缓存，并创建非 root 用户
RUN apk update && \
    apk add --no-cache tzdata && \
    ln -sf /usr/share/zoneinfo/$TZ /etc/localtime && \
    echo $TZ > /etc/timezone && \
    addgroup -S appgroup && \
    adduser -S appuser -G appgroup

# 设置工作目录
WORKDIR /app

# 从构建阶段复制二进制文件
COPY --from=builder /go/src/github.com/flipped-aurora/gin-vue-admin/server/server ./server

# 复制资源文件和配置文件
# 注意：如果 resource 目录很大，请检查是否所有文件都是必需的
COPY --from=builder /go/src/github.com/flipped-aurora/gin-vue-admin/server/resource ./resource/
COPY --from=builder /go/src/github.com/flipped-aurora/gin-vue-admin/server/config.docker.yaml ./config.docker.yaml

# 更改文件所有权给非 root 用户
RUN chown -R appuser:appgroup /app

# 切换到非 root 用户
USER appuser

# 暴露端口
EXPOSE 8888

# 启动命令
ENTRYPOINT ["./server", "-c", "config.docker.yaml"]
