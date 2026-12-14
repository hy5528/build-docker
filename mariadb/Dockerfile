FROM alpine:3.25

# 1. 安装 MariaDB 服务端和客户端，以及时区数据
RUN apk add --no-cache mariadb mariadb-client tzdata \
    && mkdir -p /run/mysqld \
    && chown -R mysql:mysql /run/mysqld /var/lib/mysql

# 2. 初始化数据库文件（首次启动必需）
# 注意：生产环境建议通过 Volume 挂载持久化数据，避免每次重启重新初始化
RUN mysql_install_db --user=mysql --datadir=/var/lib/mysql

# 3. 暴露端口
EXPOSE 3306

# 4. 设置启动命令
# --bind-address=0.0.0.0 允许外部连接；--user=mysql 确保权限正确
CMD ["mysqld", "--user=mysql", "--bind-address=0.0.0.0"]
