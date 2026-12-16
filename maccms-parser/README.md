# maccms-parser
- 一個通用的 MacCMS 解析 / 播放網頁工具。
- 蘋果CMS (MacCMS v10) 影片聚合網頁版 — 多站搜尋、內建播放器、會員帳號、歷史/收藏跨裝置同步;Docker 一行自架。
- http://你的IP:5900

amd64,arm64
```text
services:
  maccms_parser:
    image: ghcr.io/hy5528/maccms-parser66:latest
    container_name: maccms_parser
    ports:
      - "5900:5000"
    volumes:
      - ./data:/app/data
    restart: unless-stopped
    # 資源限制 - 針對小型雲端伺服器 
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 450M
        reservations:
          cpus: '0.25'
          memory: 200M
    # 環境變量
    environment:
      - PYTHONUNBUFFERED=1
      - MAX_CONCURRENT_REQUESTS=10
      - TZ=Asia/Taipei
```
arm/v7
```text
services:
  maccms_parser:
    image: ghcr.io/hy5528/maccms-parserarm32:latest
    container_name: maccms_parser
    ports:
      - "5900:5000"
    volumes:
      - ./data:/app/data
    restart: unless-stopped
    # 資源限制 - 針對小型雲端伺服器 (0.5 CPU + 512MB RAM)
    deploy:
      resources:
        limits:
          memory: 450M
        reservations:
          memory: 200M
    # 環境變量
    environment:
      - PYTHONUNBUFFERED=1
      - MAX_CONCURRENT_REQUESTS=10
      - TZ=Asia/Taipei
```
