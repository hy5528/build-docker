# 使用官方 Python 3.11 轻量级镜像
FROM python:3.11-slim

# 设置环境变量，避免交互式提示
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# 1. 安装系统依赖 (jq, net-tools 等)
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-pip python3-venv shadowsocks-libev iptables curl wget build-essential libssl-dev zlib1g-dev jq net-tools \
    && rm -rf /var/lib/apt/lists/*

# 2. 创建项目目录结构
WORKDIR /opt/ss-proxy-suite
RUN mkdir -p /opt/ss-proxy-suite/{web-manager,bin,mtproto,data}

# 3. 复制项目文件
COPY web-manager/ /opt/ss-proxy-suite/web-manager/
COPY bin/ss-manager-cli /opt/ss-proxy-suite/bin/

# 赋予 CLI 执行权限并创建软链接
RUN chmod +x /opt/ss-proxy-suite/bin/ss-manager-cli && \
    ln -sf /opt/ss-proxy-suite/bin/ss-manager-cli /usr/local/bin/ss-manager

# 4. 安装 Python 依赖 (Docker 中无需 venv，直接安装)
COPY web-manager/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
    flask \
    waitress \
    markdown \
    requests

# 5. 处理配置文件 (将 example 复制为正式配置作为默认值)
# 注意：如果外部挂载了 config.env，这里的文件会被覆盖
RUN if [ -f /opt/ss-proxy-suite/web-manager/config.env.example ]; then \
        cp /opt/ss-proxy-suite/web-manager/config.env.example /opt/ss-proxy-suite/web-manager/config.env; \
    fi

# 暴露管理面板端口 (假设是 5000)
EXPOSE 5000

# 设置工作目录
WORKDIR /opt/ss-proxy-suite/web-manager

# 启动命令 (使用 waitress 运行 flask)
CMD ["python", "-c", "from waitress import serve; from app import app; serve(app, host='0.0.0.0', port=5000)"]
