FROM python:3.15-alpine3.25

# renovate: datasource=pypi depName=zensical
ARG ZENSICAL_VERSION=0.1.7

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${ZENSICAL_VERSION}"

# the base image can be older than the security fixes of its packages, so they are upgraded here
RUN apk upgrade --no-cache && \
    pip install --no-cache-dir "zensical==${ZENSICAL_VERSION}" && \
    adduser -D -u 1000 zensical

USER zensical
WORKDIR /home/zensical

CMD [ "zensical", "--version" ]
