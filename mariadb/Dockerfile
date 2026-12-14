FROM alpine:3.25

# 1. 安装依赖并配置时区
RUN apk add --no-cache mariadb mariadb-client tzdata \
    && ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime \
    && echo "Asia/Shanghai" > /etc/timezone \
    && mkdir -p /run/mysqld /var/lib/mysql \
    && chown -R mysql:mysql /run/mysqld /var/lib/mysql

# 2. 初始化数据库（仅在镜像构建时执行一次，生成系统表）
# 注意：生产环境严禁在 CMD 中重新初始化，应使用 Volume 持久化数据
RUN mysql_install_db --user=mysql --datadir=/var/lib/mysql --auth-root-authentication-method=normal

# 3. 暴露端口
EXPOSE 3306

# 4. 启动脚本：处理首次启动的密码设置和数据目录检查
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["mysqld", "--user=mysql", "--bind-address=0.0.0.0"]
