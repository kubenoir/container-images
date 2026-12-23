FROM alpine:3.25

# renovate: datasource=apk depName=git registryUrl=https://dl-cdn.alpinelinux.org/alpine?branch=v3.25&components=main,community&arch=x86_64 extractVersion=^(?<version>.+)-r\d+$
ARG GIT_VERSION=2.56.1

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${GIT_VERSION}"

# the base image can be older than the security fixes of its packages, so they are upgraded here
# stays root: the GitLab jobs that use this image call "apk add" unconditionally
RUN apk upgrade --no-cache && \
    apk add --no-cache "git=~${GIT_VERSION}" curl

CMD [ "git", "--version" ]
