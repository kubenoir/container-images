FROM alpine:3.25

# renovate: datasource=apk depName=cppcheck registryUrl=https://dl-cdn.alpinelinux.org/alpine?branch=v3.25&components=main,community&arch=x86_64 extractVersion=^(?<version>.+)-r\d+$
ARG CPPCHECK_VERSION=2.22.0
# renovate: datasource=apk depName=doxygen registryUrl=https://dl-cdn.alpinelinux.org/alpine?branch=v3.25&components=main,community&arch=x86_64 extractVersion=^(?<version>.+)-r\d+$
ARG DOXYGEN_VERSION=1.18.0

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${CPPCHECK_VERSION}-doxygen${DOXYGEN_VERSION}"

# the base image can be older than the security fixes of its packages, so they are upgraded here
# git and curl are needed by the pipeline scripts of the cppLint job
RUN apk upgrade --no-cache && \
    apk add --no-cache \
    "cppcheck=~${CPPCHECK_VERSION}" \
    "doxygen=~${DOXYGEN_VERSION}" \
    git \
    curl

CMD [ "cppcheck", "--version" ]
