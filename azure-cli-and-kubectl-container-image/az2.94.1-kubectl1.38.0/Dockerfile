FROM ubuntu:26.04

# renovate: datasource=deb depName=azure-cli registryUrl=https://packages.microsoft.com/repos/azure-cli?suite=resolute&components=main&binaryArch=amd64 extractVersion=^(?<version>[^-]+)-
ARG AZURE_CLI_VERSION=2.94.1
# renovate: datasource=github-releases depName=kubernetes/kubernetes extractVersion=^v(?<version>.+)$
ARG KUBECTL_VERSION=1.38.0

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="az${AZURE_CLI_VERSION}-kubectl${KUBECTL_VERSION}"

# the base image can be older than the security fixes of its packages, so they are upgraded here
# pkgs.k8s.io has a separate repository for each Kubernetes minor version
RUN set -eu; \
    export DEBIAN_FRONTEND=noninteractive; \
    apt-get update; \
    apt-get upgrade -y; \
    apt-get install -y --no-install-recommends ca-certificates curl; \
    . /etc/os-release; \
    arch="$(dpkg --print-architecture)"; \
    k8s_repo="https://pkgs.k8s.io/core:/stable:/v${KUBECTL_VERSION%.*}/deb"; \
    install -d -m 0755 /etc/apt/keyrings; \
    curl -fsSL -o /etc/apt/keyrings/microsoft.asc https://packages.microsoft.com/keys/microsoft.asc; \
    curl -fsSL -o /etc/apt/keyrings/kubernetes.asc "${k8s_repo}/Release.key"; \
    chmod 0644 /etc/apt/keyrings/*.asc; \
    echo "deb [arch=${arch} signed-by=/etc/apt/keyrings/microsoft.asc] https://packages.microsoft.com/repos/azure-cli/ ${VERSION_CODENAME} main" \
        > /etc/apt/sources.list.d/azure-cli.list; \
    echo "deb [signed-by=/etc/apt/keyrings/kubernetes.asc] ${k8s_repo}/ /" \
        > /etc/apt/sources.list.d/kubernetes.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        "azure-cli=${AZURE_CLI_VERSION}-*" \
        "kubectl=${KUBECTL_VERSION}-*"; \
    rm -rf /var/lib/apt/lists/*

# non-root user (UID 1000) shipped with the Ubuntu base image
USER ubuntu
WORKDIR /home/ubuntu

CMD [ "bash" ]
