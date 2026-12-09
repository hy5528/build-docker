# 使用轻量级的 Python 3.9 镜像作为基础
FROM python:3.9-slim

# 设置工作目录
WORKDIR /app

# 安装必要的系统依赖（如 jq 等，如果 CLI 工具需要的话）
RUN apt-get update && apt-get install -y --no-install-recommends shadowsocks-libev python3 python3-pip python3-venv jq net-tools \
    && rm -rf /var/lib/apt/lists/*

# 复制依赖文件并安装 Python 包
# 建议先在项目根目录创建一个 requirements.txt，包含: flask, waitress, markdown, requests
COPY web-manager/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 复制项目文件
COPY web-manager/ /app/web-manager/
COPY bin/ss-manager-cli /usr/local/bin/ss-manager

# 赋予 CLI 工具执行权限
RUN chmod +x /usr/local/bin/ss-manager

# 暴露 Web 面板端口
EXPOSE 9090

# 使用 waitress 生产级服务器启动 Flask 应用
CMD ["waitress-serve", "--host=", "--port=8080", "web-manager.app:app"]
