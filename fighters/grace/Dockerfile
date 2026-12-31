FROM debian:trixie-slim AS toolchain
ARG VERSION=v0.5.2
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
 && arch="$(uname -m)" \
 && case "$arch" in x86_64|amd64) target=x86_64 ;; aarch64|arm64) target=aarch64 ;; *) echo "unsupported arch: $arch" >&2; exit 1 ;; esac \
 && tarball="grace-${VERSION}-${target}-unknown-linux-gnu.tar.gz" \
 && base="https://github.com/egoist/grace/releases/download/${VERSION}" \
 && curl -fsSLO "${base}/${tarball}" \
 && curl -fsSLO "${base}/SHA256SUMS.txt" \
 && grep " ${tarball}\$" SHA256SUMS.txt | sha256sum -c - \
 && tar -xzf "${tarball}" -C /usr/local/bin grace \
 && chmod +x /usr/local/bin/grace \
 && /usr/local/bin/grace --version

FROM debian:trixie-slim AS grace-dev
COPY --from=toolchain /usr/local/bin/grace /usr/local/bin/grace

FROM debian:trixie-slim AS grace-app
