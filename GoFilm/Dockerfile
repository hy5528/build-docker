FROM python:3.11-alpine

# 设置环境变量
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# 安装系统依赖
# build-base: 包含 gcc, g++, make 等编译工具
# libxml2-dev, libxslt-dev: lxml 所需的编译头文件
# curl: 用于健康检查 (Alpine 默认没有 curl，只有 wget)
RUN apk update \
 && apk add --no-cache build-base libxml2-dev libxslt-dev curl \
 && rm -rf /var/cache/apk/*

# 创建非 root 用户
# Alpine 使用 addgroup 和 adduser
RUN addgroup -S app && adduser -S app -G app -h /app -s /sbin/nologin

WORKDIR /app

COPY requirements.txt ./

# 安装 Python 依赖
# 注意：如果 requirements.txt 中有 numpy/pandas 等，建议在多阶段构建中处理，
# 或者确保它们有 musl-linux 的 wheel。否则编译可能非常慢或失败。
RUN pip install --no-cache-dir -r requirements.txt

# 清理编译依赖以减小镜像体积
# 保留 curl 用于健康检查，移除 build-base 和开发库
RUN apk del build-base libxml2-dev libxslt-dev \
 && rm -rf /var/cache/apk/*

COPY . ./

# 更改文件所有权
RUN chown -R app:app /app

# 切换到非 root 用户
USER app

EXPOSE 8000

# 健康检查
# 使用 curl 检查健康端点
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
    CMD curl -fsS http://127.0.0.1:8000/health || exit 1

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
