# -------------------------
# 阶段 1: Builder (构建环境)
# -------------------------
FROM python:3.11-alpine AS builder

# 安装编译所需的系统依赖
# build-base: 包含 gcc, g++, make 等编译工具
# libxml2-dev, libxslt-dev, libssl-dev: 编译 lxml, cryptography 等库所需的头文件
# linux-headers: 某些 C 扩展编译需要
RUN apk add --no-cache \
    build-base \
    libxml2-dev \
    libxslt-dev \
    libffi-dev \
    openssl-dev \
    linux-headers

# 设置环境变量
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# 复制依赖文件并安装 Python 包
# 在此阶段编译所有 C 扩展
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# -------------------------
# 阶段 2: Runtime (运行环境)
# -------------------------
FROM python:3.11-alpine

# 安装运行时必需的系统库和工具
# libxml2, libxslt, libssl: lxml 和 ssl 模块运行时依赖
# curl: 用于健康检查
# libstdc++: 某些 C++ 编译的库可能需要
RUN apk add --no-cache \
    libxml2 \
    libxslt \
    libssl3 \
    libffi \
    curl \
    libstdc++

# 创建非 root 用户
RUN addgroup -S app && adduser -S app -G app -h /app -s /sbin/nologin

WORKDIR /app

# 从 builder 阶段复制已安装的 Python 包
# 这样避免了在最终镜像中安装 gcc 等编译工具
COPY --from=builder /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY --from=builder /usr/local/bin /usr/local/bin

# 复制应用代码
COPY . ./

# 更改所有权
RUN chown -R app:app /app

# 切换用户
USER app

# 暴露端口
EXPOSE 8000

# 健康检查
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
    CMD curl -fsS http://127.0.0.1:8000/health || exit 1

# 启动应用
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
