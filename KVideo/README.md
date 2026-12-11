# kvideo
- 现代化视频聚合播放平台
- http://你的IP:3050


kvrocks储存
```text
services:
  kvideo:
    image: ghcr.io/hy5528/kvideo66:latest
    container_name: kvideo
    restart: always
    ports:
      - '3050:3000'
    environment:
      - ADMIN_USERNAME=admin
      - ADMIN_PASSWORD=ww123456
      - AUTH_SECRET=8016ac793e43b59f8b16d77bd8c26659
      - KVROCKS_URL=redis://kvideo-kvrocks:6666
      - ALLOW_REGISTRATION=${ALLOW_REGISTRATION:-true}
    depends_on:
      - kvideo-kvrocks

  # 所有账户、视频源、收藏/历史等数据都在 kvrocks-data 卷中。
  kvideo-kvrocks:
    image: apache/kvrocks
    container_name: kvideo-kvrocks
    restart: unless-stopped
    ports:
      - '6666:6666'
    volumes:
      - kvrocks-data:/var/lib/kvrocks

volumes:
  kvrocks-data:

```
redis储存
```text
services:
  kvideo:
    image: ghcr.io/hy5528/kvideo66:latest
    container_name: kvideo
    restart: always
    ports:
      - '3050:3000'
    environment:
      - ADMIN_USERNAME=admin
      - ADMIN_PASSWORD=ww123456
      - AUTH_SECRET=6014ac793e43b59f8b16d77bd8c26418
      - NEXT_PUBLIC_STORAGE_TYPE=redis
      - REDIS_URL=redis://kvideo-redis:6379
      - ALLOW_REGISTRATION=${ALLOW_REGISTRATION:-true}
    depends_on:
      - kvideo-redis

  # 所有账户、视频源、收藏/历史等数据都在 data 卷中。
  kvideo-redis:
    image: ghcr.io/hy5528/redis:alpine
    container_name: kvideo-redis
    restart: always
    command: redis-server --save 60 1 --loglevel warning
    volumes:
      - ./data:/data





```

