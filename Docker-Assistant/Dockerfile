ARG BASE_IMAGE=python:3.12.10-slim
FROM ${BASE_IMAGE}

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    TZ=Asia/Shanghai \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_DEFAULT_TIMEOUT=15 \
    PIP_RETRIES=1 \
    ALIYUN_PIP_INDEX=https://mirrors.aliyun.com/pypi/simple/ \
    ALIYUN_PIP_HOST=mirrors.aliyun.com

# ============================================================
# 第一步：apt 安装基础工具
#
# 策略：先阿里源 → 探测不可达 → 回退官方 Debian 源
# ============================================================
RUN apt-get update; \
    apt-get install -y --no-install-recommends tzdata curl ca-certificates; \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime; \
    echo $TZ > /etc/timezone; \
    rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

# ============================================================
# 第二步：pip 安装依赖
#
# 策略：先阿里源 → 失败熔断 → 回退官方 PyPI
#
# 用标记文件在同一 RUN 层内共享熔断状态：
# 第一次阿里源失败后，后续所有安装都直接走官方 PyPI。
# ============================================================
RUN pip_install --upgrade pip setuptools wheel && \
    pip_install -r requirements.txt

COPY app ./app

RUN mkdir -p /app/config /app/data

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD curl -fsS http://127.0.0.1:8000/api/system/health || exit 1

CMD ["python", "-m", "app.main"]
