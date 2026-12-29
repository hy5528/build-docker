# ysp-live
- IPTV稳定高清快速
- http://IP:8767/all.m3u
```text
services:
  ysp-live:
    image: ghcr.io/hy5528/ysp-live66:latest
    container_name: ysp-live
    restart: unless-stopped
    network_mode: host
    dns:
      # 首选路由器本机 dnsmasq：海外源域名走代理侧解析，避免直连公共 DNS 被污染
      - ${YSP_DNS:-192.168.2.90}
      - 223.5.5.5
      - 119.29.29.29
      - 202.103.225.68
    volumes:
      - ./data:/app/data
    environment:
      - TZ=Asia/Shanghai
      - PYTHONUNBUFFERED=1
      - YSP_DATA_DIR=/app/data
      # 伴生引擎（ysp-engine.js）随主程序自动启动，用于央视/卫视快速解析
      # 注意：NODE_OPTIONS 只能放 node 自身参数，--optimize-for-size 是 V8 参数，
      # 放进 NODE_OPTIONS 会让 node 直接报错退出，导致引擎启动失败
      - NODE_OPTIONS=--max-old-space-size=256
      # 华视界扩展线路（港澳台/海外/体育/电影等），填 token 后启用；留空则关闭
      - YSP_HSJ_TOKEN=${YSP_HSJ_TOKEN:-}
      # 海外分组经网关中转（国内直连 302）；off/0 关闭，all/1 全部中转
      - YSP_HSJ_RELAY=${YSP_HSJ_RELAY:-overseas}
      # 海外分组中转使用的 HTTP 代理（如 http://192.168.1.2:7890），留空直连
      - YSP_HSJ_PROXY=${YSP_HSJ_PROXY:-}
      # 组播分组：默认自动识别本机国内 IP 归属省份+运营商；如需手动指定填如 河北联通（留空自动识别）
      - YSP_MC_REGION=${YSP_MC_REGION:-}
      # 组播分组开关：1 启用（默认），0 关闭（不输出组播分组）
      - YSP_MC_ENABLED=${YSP_MC_ENABLED:-1}
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```
