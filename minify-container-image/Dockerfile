FROM node:24-alpine3.25

# renovate: datasource=npm depName=minify
ARG MINIFY_VERSION=15.3.1

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${MINIFY_VERSION}"

# the base image can be older than the security fixes of its packages, so they are upgraded here
# stays root: the GitLab jobs rewrite files and artifacts that belong to root
RUN apk upgrade --no-cache && \
    npm install --global --no-fund --no-audit "minify@${MINIFY_VERSION}" && \
    npm cache clean --force

CMD [ "minify", "--version" ]
