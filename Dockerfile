ARG UBUNTU_VERSION=26.04

FROM ubuntu:${UBUNTU_VERSION}

# Zellij version to install from GitHub Releases. Use a tag like "0.43.1" or
# "latest" to resolve the most recent release at build time.
ARG ZELLIJ_VERSION=latest

# Base tooling: TLS roots, curl/git for Nix & chezmoi, xz for Nix,
# mkcert (+ NSS tools) for local certificates, and chezmoi for the dotfiles.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git openssh-client xz-utils libnss3-tools mkcert \
 && rm -rf /var/lib/apt/lists/*

# Download the zellij binary from the GitHub Releases page and install it to
# /usr/local/bin. The musl build is statically linked, so it runs on any glibc.
ARG TARGETARCH
RUN set -eux; \
    case "${TARGETARCH:-amd64}" in \
      amd64) arch="x86_64" ;; \
      arm64) arch="aarch64" ;; \
      *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    if [ "${ZELLIJ_VERSION}" = "latest" ]; then \
      version="$(curl -fsSL -o /dev/null -w '%{url_effective}' \
        https://github.com/zellij-org/zellij/releases/latest \
        | sed 's#.*/tag/v\?##')"; \
    else \
      version="${ZELLIJ_VERSION#v}"; \
    fi; \
    curl -fsSL \
      "https://github.com/zellij-org/zellij/releases/download/v${version}/zellij-${arch}-unknown-linux-musl.tar.gz" \
      -o /tmp/zellij.tar.gz; \
    tar -xzf /tmp/zellij.tar.gz -C /usr/local/bin zellij; \
    rm /tmp/zellij.tar.gz; \
    chmod +x /usr/local/bin/zellij; \
    zellij --version

USER ubuntu
ENV USER=ubuntu \
    HOME=/home/ubuntu
WORKDIR /home/ubuntu

# Local CA + leaf certificate for the zellij web server's TLS. Point the
# zellij config's web_server_cert / web_server_key at the files below.
RUN mkdir -p /home/ubuntu/.config/zellij \
 && mkcert -cert-file /home/ubuntu/.config/zellij/cert.pem \
           -key-file  /home/ubuntu/.config/zellij/key.pem \
           localhost 127.0.0.1 0.0.0.0

COPY NOTICE /usr/share/doc/zellij-ubuntu/NOTICE

EXPOSE 8082

CMD ["bash", "-lc", "exec zellij web --ip 0.0.0.0 --cert /home/ubuntu/.config/zellij/cert.pem --key /home/ubuntu/.config/zellij/key.pem"]
