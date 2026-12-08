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
    for t in linux/amd64 linux/arm64 linux/arm/v7 windows/amd64 windows/arm64 darwin/amd64 darwin/arm64; do \
      os=${t%/*}; arch=${t#*/}; ext=; [ "$os" = windows ] && ext=.exe; \
      GOOS=$os GOARCH=$arch go build -trimpath -ldflags "$ldf" -o "/out/dl/swr-mirror-$os-$arch$ext" ./cmd/swr-mirror; \
    done

FROM alpine:3.21
ARG TARGETARCH
ARG ORAS_VERSION=1.4.0
# Trivy：固定版本并校验 sha256（修改版本时需要同时更新下面两个校验和，取自 trivy_<版本>_checksums.txt）
ARG TRIVY_VERSION=0.76.2
ARG TRIVY_SHA256_AMD64=bc0fc726e017b8927a62b2d3531d7a84ee01769daf5c99ed866dced54089fdbf
ARG TRIVY_SHA256_ARM64=ab9d51f86e6a5fb936f605faff6b593ac51bc378fff4d3e8b9d58358b9c367c3
RUN set -eux; \
    apk add --no-cache bash coreutils curl jq skopeo ca-certificates tzdata tini; \
    mkdir -p /etc/containers; \
    echo '{"default":[{"type":"insecureAcceptAnything"}]}' > /etc/containers/policy.json; \
    tgz="oras_${ORAS_VERSION}_linux_${TARGETARCH}.tar.gz"; \
    base="https://github.com/oras-project/oras/releases/download/v${ORAS_VERSION}"; \
    curl -fsSL --retry 3 -o "/tmp/$tgz" "$base/$tgz"; \
    curl -fsSL --retry 3 "$base/oras_${ORAS_VERSION}_checksums.txt" | awk -v f="$tgz" '$2 == f' | (cd /tmp && sha256sum -c -); \
    tar xzf "/tmp/$tgz" -C /usr/local/bin oras; \
    rm -f "/tmp/$tgz"; \
    case "$TARGETARCH" in amd64) ta=64bit; ts=$TRIVY_SHA256_AMD64 ;; arm64) ta=ARM64; ts=$TRIVY_SHA256_ARM64 ;; arm/v7) ta=ARM64; ts=$TRIVY_SHA256_arm/v7 ;; *) echo "不支持的架构 $TARGETARCH"; exit 1 ;; esac; \
    tgz="trivy_${TRIVY_VERSION}_Linux-${ta}.tar.gz"; \
    curl -fsSL --retry 3 -o "/tmp/$tgz" "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/$tgz"; \
    echo "$ts  /tmp/$tgz" | sha256sum -c -; \
    tar xzf "/tmp/$tgz" -C /usr/local/bin trivy; \
    rm -f "/tmp/$tgz"; \
    adduser -D -u 10001 -h /home/app app; \
    mkdir -p /data && chown app:app /data; \
    skopeo --version; oras version; trivy --version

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
