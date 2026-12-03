# kvideo
- 现代化视频聚合播放平台
- http://你的IP:3050
- 内存过量提交功能处于未开启的状态: 编辑系统内核配置文件nano /etc/sysctl.conf，
- 在文件末尾新增一行配置：vm.overcommit_memory = 1
- 保存文件后执行命令sysctl -p加载新配置（无需重启系统即可完成永久生效，也可按提示要求重启系统使配置完全写入内核）。
 - 配置完成后，你可以通过执行sysctl vm.overcommit_memory验证修改结果，返回值为1即代表配置已正确生效，警告也将不再触发。

kvrocks储存
```text
services:
  kvideo:
    image: ghcr.nju.edu.cn/hy5528/kvideo66:latest
    container_name: kvideo
    restart: always
    ports:
      - '3050:3000'
    environment:
      - USERNAME=admin
      - PASSWORD=ww123456
      - AUTH_SECRET=6014ac793e43b59f8b16d77bd8c26419
      - SUBSCRIPTION_SOURCES='https://gh-proxy.org/https://github.com/hy5528/build-docker/blob/main/KVideo/config.json'
      - NEXT_PUBLIC_STORAGE_TYPE=kvrocks
      - KVROCKS_URL=redis://moontv-kvrocks:6666
      - ALLOW_REGISTRATION=${ALLOW_REGISTRATION:-true}
    networks:
      - kvideo-network
    depends_on:
      - kvideo-kvrocks

  kvideo-kvrocks:
    image: apache/kvrocks
    container_name: kvideo-kvrocks
    restart: always
    volumes:
      - kvrocks-data:/var/lib/kvrocks
    networks:
      - kvideo-network

networks:
  kvideo-network:
    driver: bridge

volumes:
  kvrocks-data:

```
redis储存
```text
services:
  kvideo:
    image: ghcr.nju.edu.cn/hy5528/kvideo66:latest
    container_name: kvideo
    restart: always
    ports:
      - '3050:3000'
    environment:
      - USERNAME=admin
      - PASSWORD=ww123456
      - AUTH_SECRET=6014ac793e43b59f8b16d77bd8c26419
      - SUBSCRIPTION_SOURCES='https://gh-proxy.org/https://github.com/hy5528/build-docker/blob/main/KVideo/config.json'
      - NEXT_PUBLIC_STORAGE_TYPE=redis
      - REDIS_URL=redis://kvideo-redis:6379
      - ALLOW_REGISTRATION=${ALLOW_REGISTRATION:-true}
    networks:
      - kvideo-network
    depends_on:
      - kvideo-redis

  kvideo-redis:
    image: ghcr.nju.edu.cn/hy5528/redis:alpine
    container_name: kvideo-redis
    restart: always
    command: redis-server --maxmemory 256mb --maxmemory-policy allkeys-lru --appendonly yes
    volumes:
      - ./data:/data
    networks:
      - kvideo-network

networks:
  kvideo-network:
    driver: bridge

```

