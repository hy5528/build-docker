-  ` /opt` 目录下建立EcoHub目录。下载docker-compose.yml到EcoHub目录。
- 在 `/opt/EcoHub/` 目录下执行命令 `docker-compose up -d` 
- 在浏览器中访问管理后台: http://xxx.xxx.xxx/manage  , 
- 登录 默认 用户名 密码: `admin admin`
- 使用后台功能中的采集管理功能进行影视数据采集。
- 
docker-compose.yml
- amd64,arm64用的

 ```text
version: "3.8"

services:
  mysql:
    container_name: Eco-mysql
    image: ghcr.nju.edu.cn/hy5528/mysql:latest
    restart: always
    environment:
      MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD:-ecohub}
      MYSQL_DATABASE: ${MYSQL_DBNAME:-eco}
      MYSQL_USER: ${MYSQL_USER:-eco}
      MYSQL_PASSWORD: ${MYSQL_PASSWORD:-ecohub}
    volumes:
      - ./data/mysql:/var/lib/mysql
    networks:
      - Eco-network
    healthcheck:
      test:
        [
          "CMD-SHELL",
          "mysqladmin ping -h 127.0.0.1 -uroot -p$$MYSQL_ROOT_PASSWORD --silent",
        ]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 30s

  redis:
    container_name: Eco-redis
    image: ghcr.nju.edu.cn/hy5528/redis:alpine
    restart: always
    environment:
      REDIS_PASSWORD: ${REDIS_PASSWORD:-ecohub}
    command: ["redis-server", "--requirepass", "${REDIS_PASSWORD:-ecohub}"]
    volumes:
      - ./data/redis:/data
    networks:
      - Eco-network
    healthcheck:
      test: ["CMD-SHELL", "redis-cli -a $${REDIS_PASSWORD} ping | grep PONG"]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 10s

  ecohub:
    container_name: Eco-hub
    image: ghcr.nju.edu.cn/hy5528/ecohub66:latest
    restart: always
    environment:
      JWT_SECRET: ${JWT_SECRET:-ecohub_2026!local@dev_secret$$001}
      MYSQL_HOST: ${MYSQL_HOST:-mysql}
      MYSQL_PORT: ${MYSQL_PORT:-3306}
      MYSQL_USER: ${MYSQL_USER:-eco}
      MYSQL_PASSWORD: ${MYSQL_PASSWORD:-ecohub}
      MYSQL_DBNAME: ${MYSQL_DBNAME:-eco}
      REDIS_HOST: ${REDIS_HOST:-redis}
      REDIS_PORT: ${REDIS_PORT:-6379}
      REDIS_PASSWORD: ${REDIS_PASSWORD:-ecohub}
      REDIS_DB: ${REDIS_DB:-0}
      ECOHUB_ADMIN_PASSWORD: ${ECOHUB_ADMIN_PASSWORD:-admin}
    ports:
      # 前台与管理后台（如需不对公网暴露裸端口，可写为 127.0.0.1:${WEB_PORT:-3000}:3000 配合反向代理）
      - 3030:3000
      # 后端 API 直连（供 TVBox / 播放器直连；如无需直连可直接注释此行）
      - 0.0.0.0:18080:8080
    volumes:
      - ./data/uploads:/app/static/upload
      # 后台「立即升级」通过 socket 拉 latest 并重建本容器
      - /var/run/docker.sock:/var/run/docker.sock
    networks:
      - Eco-network
    extra_hosts:
      - "host.docker.internal:host-gateway"
    depends_on:
      mysql:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test:
        ["CMD-SHELL", "wget -q -O /dev/null http://localhost:8080/api/config/basic"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s

networks:
  Eco-network:
    driver: bridge
```
- arm32用的

 ```text
version: "3.8"

services:
  mysql:
    container_name: Eco-mysql
    image: ghcr.nju.edu.cn/hy5528/mariadb:latest
    restart: always
    environment:
      # 建议在生产环境通过 .env 文件设置强密码
      MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD:-ecohub}
      MYSQL_DATABASE: ${MYSQL_DBNAME:-eco}
      MYSQL_USER: ${MYSQL_USER:-eco}
      MYSQL_PASSWORD: ${MYSQL_PASSWORD:-ecohub}
    volumes:
      - ./data/mysql:/var/lib/mysql
    networks:
      - Eco-network
    healthcheck:
      test: ["CMD-SHELL", "mysqladmin ping -h 127.0.0.1 -uroot -p$$MYSQL_ROOT_PASSWORD --silent"]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 30s

  redis:
    container_name: Eco-redis
    image: ghcr.nju.edu.cn/hy5528/redis:alpine
    restart: always
    # 开启 AOF 持久化以提高数据安全性
    command: ["redis-server", "--requirepass", "${REDIS_PASSWORD:-ecohub}", "--appendonly", "yes"]
    volumes:
      - ./data/redis:/data
    networks:
      - Eco-network
    healthcheck:
      # 使用 --no-auth-warning 减少日志中的安全警告（如果 redis-cli 版本支持）
      test: ["CMD-SHELL", "redis-cli -a $${REDIS_PASSWORD} --no-auth-warning ping | grep PONG"]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 10s

  ecohub:
    container_name: Eco-hub
    image: ghcr.nju.edu.cn/hy5528/ecohub-arm32:latest
    restart: always
    environment:
      # 复杂字符串建议加双引号，防止 YAML 解析错误
      JWT_SECRET: "${JWT_SECRET:-ecohub_2026!local@dev_secret$$001}"
      MYSQL_HOST: ${MYSQL_HOST:-mysql}
      MYSQL_PORT: ${MYSQL_PORT:-3306}
      MYSQL_USER: ${MYSQL_USER:-eco}
      MYSQL_PASSWORD: ${MYSQL_PASSWORD:-ecohub}
      MYSQL_DBNAME: ${MYSQL_DBNAME:-eco}
      REDIS_HOST: ${REDIS_HOST:-redis}
      REDIS_PORT: ${REDIS_PORT:-6379}
      REDIS_PASSWORD: ${REDIS_PASSWORD:-ecohub}
      REDIS_DB: ${REDIS_DB:-0}
      ECOHUB_ADMIN_PASSWORD: ${ECOHUB_ADMIN_PASSWORD:-admin}
    ports:
      # Web 前端/管理后台
      - "3030:3000"
      # 后端 API
      # 安全建议：如果不需要公网直接访问 API，请改为 "127.0.0.1:18080:8080"
      - "0.0.0.0:18080:8080"
    volumes:
      - ./data/uploads:/app/static/upload
      # 注意：挂载 docker.sock 允许容器控制宿主机 Docker，存在安全风险
      # 仅在使用“立即升级”等需要 Docker 操作的功能时才需要
      - /var/run/docker.sock:/var/run/docker.sock
    networks:
      - Eco-network
    extra_hosts:
      - "host.docker.internal:host-gateway"
    depends_on:
      mysql:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      # 确保 wget 失败时返回非零退出码，以便 Docker 识别 unhealthy
      test: ["CMD-SHELL", "wget -q -O /dev/null http://localhost:8080/api/config/basic || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s

networks:
  Eco-network:
    driver: bridge

```
