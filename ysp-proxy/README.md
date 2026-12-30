ysp-proxy
- 多源聚合：汇聚多个直播与体育源，支持自动生成 M3U / TXT 分组列表与 7 天 EPG 节目单（部分频道支持 4K 与 央视频7天回看）
- 轻量省内存：Go 网关 + Rust 原生解扰引擎，玩客云等 ARMv7 小盒子常驻仅十几 MB 内存，256MB 内存上限稳跑。
- 网页总控台：自带「全身体检」排查网络、代理、各源状态、EPG 与台标；支持网页热改配置、分组排序、隐藏频道与逐频道代理/直连分流。
- 自动更新提示：控制台右上角版本按钮支持检查最新版本与分类更新日志（Docker 与原生自动识别对应升级方式，也可通过环境变量关闭）。
- Docker 部署
- 把下面命令里的 192.168.2.205 改成你这台设备自己的局域网 IP，直接执行：
```text
docker run -d --name ysp-proxy --restart unless-stopped \
  -p 8090:8090 \
  -e TZ=Asia/Shanghai \
  -e YSP_PUBLIC_BASE_URL=http://192.168.2.205:8090 \
  -v ysp-proxy-data:/opt/ysp-proxy/data \
  ghcr.io/hy5528/ysp-proxy66:latest
```
- 如果用 Docker Compose，新建 docker-compose.yml,目录下执行命令 docker-compose up -d
```text
services:
  ysp-proxy:
    image: ghcr.io/hy5528/ysp-proxy66:latest
    container_name: ysp-proxy
    restart: unless-stopped
    ports:
      - "8090:8090"
    environment:
      - TZ=Asia/Shanghai
      - YSP_PUBLIC_BASE_URL=http://192.168.2.205:8090
      - GOMEMLIMIT=100MiB
    volumes:
      - ysp-proxy-data:/opt/ysp-proxy/data
    mem_limit: 256m

volumes:
  ysp-proxy-data:
```
-  浏览器打开：http://你的设备IP:8090  （进入聚合直播总控台）
-  播放器填入付费地址：
   - M3U 列表：http://你的设备IP:8090/yuanzl77
   - TXT 列表：http://你的设备IP:8090/yuanzl77.txt
   - EPG 节目单：http://你的设备IP:8090/epg.xml.gz
-  点击页面右上角版本号（如 v2.0.0）可查看更新日志或手动检查更新。
