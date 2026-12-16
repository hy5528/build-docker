# 使用官方 Python 映像檔作為基礎
FROM python:3.11-alpine

# 1. 设置环境变量：禁用 Python 输出缓冲，确保日志实时显示
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# 2. 安装系统依赖
# curl: 用于健康检查
# libffi-dev & gcc: 如果 requirements 中有 C 扩展库(如 cryptography)，需要这些编译依赖
# 如果不需要编译，可移除 build-base 以减小体积
RUN apk add --no-cache \
    curl \
    linux-headers

# 3. 設定工作目錄
WORKDIR /app

# 4. 創建非 root 用戶 (安全性最佳實踐)
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# 5. 複製依賴檔案並安裝
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# 6. 複製專案所有檔案到工作目錄
COPY . .

# 7. 更改文件所有权，确保非 root 用户有权限读取
RUN chown -R appuser:appgroup /app

# 8. 宣告資料 Volume
VOLUME /app/data

# 9. 宣告容器對外的連接埠
EXPOSE 5000

# 10. 添加健康检查
# 假设应用有一个 /health 端点返回 200 OK
# 如果没有，可以使用 wget 或 python 脚本探测端口连通性
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:5000/health || exit 1

# 11. 切換到非 root 用戶
USER appuser

# 12. 啟動 Gunicorn
CMD ["gunicorn", \
     "--worker-class", "sync", \
     "--workers", "2", \
     "--timeout", "120", \
     "--graceful-timeout", "25", \
     "--max-requests", "800", \
     "--max-requests-jitter", "80", \
     "--keep-alive", "4", \
     "--preload", \
     "--bind", "0.0.0.0:5000", \
     "--access-logfile", "-", \
     "--error-logfile", "-", \
     "web_app:app"]
