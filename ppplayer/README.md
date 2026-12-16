# PPPlayer
- PPPlayer 是一款基于 Python + pywebview 的开源视频聚合播放桌面应用。
- 聚合播放器，支持苹果CMS / 飞飞CMS / 海洋CMS 等多种影视 CMS API 接口，内置 M3U8 智能广告过滤与媒体嗅探。
- http://你的IP:19527
```text
docker run -d --name ppplayer -p 19527:19527 \
  -v /opt/PPPlayer/ppplayer-data:/app/data \
  --restart unless-stopped \
  ghcr.io/hy5528/ppplayer66:latest
```
