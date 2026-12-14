#!/bin/sh
set -e

# 如果数据目录为空，说明是首次启动，需要初始化并设置密码
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "=> Initializing database..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql --auth-root-authentication-method=normal
    
    # 启动临时实例以设置密码
    mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking &
    pid="$!"
    
    # 等待 MySQL 就绪
    for i in {30..0}; do
        if mysqladmin -u root ping &>/dev/null; then
            break
        fi
        echo '=> Waiting for DB to start...'
        sleep 1
    done

    # 设置 Root 密码（从环境变量获取，默认为空则不安全，建议强制设置）
    ROOT_PASS=${MARIADB_ROOT_PASSWORD:-""}
    if [ -z "$ROOT_PASS" ]; then
        echo "=> WARNING: No password set for root. Using empty password (INSECURE)!"
        mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING ''; FLUSH PRIVILEGES;"
    else
        mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('$ROOT_PASS'); FLUSH PRIVILEGES;"
        echo "=> Root password set."
    fi

    # 关闭临时实例
    kill "$pid"
    wait "$pid"
fi

# 执行传入的命令（通常是 mysqld）
exec "$@"
