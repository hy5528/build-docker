# 阶段 1: 构建阶段
FROM python:3.11-slim AS builder

ENV PIP_NO_CACHE_DIR=1

RUN apt-get update && apt-get install -y --no-install-recommends gcc libxml2-dev libxslt1-dev

WORKDIR /app
COPY requirements.txt ./
RUN pip install --prefix=/install -r requirements.txt

# 阶段 2: 运行阶段
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# 只复制编译好的 Python 包，无需 gcc
COPY --from=builder /install /usr/local

# 安装运行时所需的系统库（如 libxml2, libxslt1，但不需要 dev 头文件和 gcc）
RUN apt-get update && apt-get install -y --no-install-recommends libxml2 libxslt1.1 curl \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -r app && useradd -r -g app -d /app -s /usr/sbin/nologin app
WORKDIR /app
COPY . ./
RUN chown -R app:app /app
USER app

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
    CMD curl -fsS http://127.0.0.1:8000/health || exit 1
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
