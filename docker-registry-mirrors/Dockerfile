# swr-mirror 私有化同步服务镜像：swr-mirror serve + skopeo + oras + trivy（漏洞扫描，可选）+ 同步脚本。
# 部署见 deploy/docker-compose.yml。本地构建：docker build -t swr-mirror-server .

FROM --platform=$BUILDPLATFORM golang:1.24-alpine AS build
ARG VERSION=dev
ARG COMMIT=none
ARG TARGETARCH
WORKDIR /src
COPY go.mod ./
COPY cmd ./cmd
COPY internal ./internal
ENV CGO_ENABLED=0
# 服务本身，以及在 /dl/ 下提供给内网用户下载的各平台命令行工具
RUN set -eux; \
    ldf="-s -w -X main.version=${VERSION} -X main.commit=${COMMIT}"; \
    GOOS=linux GOARCH=${TARGETARCH} go build -trimpath -ldflags "$ldf" -o /out/swr-mirror ./cmd/swr-mirror; \
    mkdir -p /out/dl; \
    for t in linux/amd64 linux/arm64 linux/arm/v7 windows/amd64 windows/arm64 windows/arm/v7 darwin/amd64 darwin/arm64 darwin/arm/v7; do \
      os=${t%/*}; arch=${t#*/}; ext=; [ "$os" = windows ] && ext=.exe; \
      GOOS=$os GOARCH=$arch go build -trimpath -ldflags "$ldf" -o "/out/dl/swr-mirror-$os-$arch$ext" ./cmd/swr-mirror; \
    done

FROM alpine:3.21
ARG TARGETARCH
ARG ORAS_VERSION=1.4.0


COPY --from=build /out/swr-mirror /usr/local/bin/swr-mirror
COPY --from=build /out/dl /opt/swr-mirror/dl
COPY .github/scripts/common.sh .github/scripts/sync-image.sh .github/scripts/sync-file.sh .github/scripts/sync-hf.sh /opt/swr-mirror/scripts/
COPY tools/ollama-pull.sh tools/file-pull.sh tools/hf-pull.sh tools/install.sh tools/install.ps1 /opt/swr-mirror/tools/

ENV DATA_DIR=/data \
    SCRIPTS_DIR=/opt/swr-mirror/scripts \
    TOOLS_DIR=/opt/swr-mirror/tools \
    DOWNLOADS_DIR=/opt/swr-mirror/dl \
    LISTEN=:8080
USER app
WORKDIR /home/app
VOLUME /data
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s CMD curl -fsS http://127.0.0.1:8080/healthz >/dev/null || exit 1
ENTRYPOINT ["/sbin/tini", "--", "swr-mirror"]
CMD ["serve"]
