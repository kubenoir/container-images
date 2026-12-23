FROM alpine:3.25

# renovate: datasource=apk depName=ansible registryUrl=https://dl-cdn.alpinelinux.org/alpine?branch=v3.25&components=main,community&arch=x86_64 extractVersion=^(?<version>.+)-r\d+$
ARG ANSIBLE_VERSION=15.1.0

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${ANSIBLE_VERSION}"

# the base image can be older than the security fixes of its packages, so they are upgraded here
RUN apk upgrade --no-cache && \
    apk add --no-cache "ansible=~${ANSIBLE_VERSION}" && \
    adduser -D -u 1000 ansible

USER ansible
WORKDIR /home/ansible

CMD [ "ansible", "--version" ]
