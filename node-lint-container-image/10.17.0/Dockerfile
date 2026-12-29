FROM node:26-alpine3.25

# renovate: datasource=npm depName=eslint
ARG ESLINT_VERSION=10.17.0

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${ESLINT_VERSION}"

COPY node/ /opt/node-lint/node/
COPY web/ /opt/node-lint/web/

# the base image can be older than the security fixes of its packages, so they are upgraded here
# stays root: the lint jobs work with git in a checkout that belongs to root
RUN set -eu; \
    grep -q "\"eslint\": \"${ESLINT_VERSION}\"" /opt/node-lint/node/package.json; \
    apk upgrade --no-cache; \
    apk add --no-cache git; \
    for dir in node web; do \
        (cd "/opt/node-lint/${dir}" && npm ci --ignore-scripts --no-audit --no-fund); \
    done; \
    npm cache clean --force; \
    ln -s /opt/node-lint/node/node_modules/.bin/eslint /usr/local/bin/eslint; \
    ln -s /opt/node-lint/web/node_modules/.bin/stylelint /usr/local/bin/stylelint; \
    ln -s /opt/node-lint/web/node_modules/.bin/html-validate /usr/local/bin/html-validate

CMD [ "eslint", "--version" ]
