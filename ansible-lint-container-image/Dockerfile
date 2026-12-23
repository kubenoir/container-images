FROM python:3.14-alpine3.25

# renovate: datasource=pypi depName=ansible-lint
ARG ANSIBLE_LINT_VERSION=26.11.1

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${ANSIBLE_LINT_VERSION}"

COPY requirements.txt /opt/ansible-lint/requirements.txt

# the base image can be older than the security fixes of its packages, so they are upgraded here
# stays root: the ansibleLint job works with git in a checkout that belongs to root
RUN set -eu; \
    grep -q "^ansible-lint==${ANSIBLE_LINT_VERSION} " /opt/ansible-lint/requirements.txt; \
    apk upgrade --no-cache; \
    apk add --no-cache git; \
    pip install --no-cache-dir --root-user-action=ignore --require-hashes -r /opt/ansible-lint/requirements.txt

CMD [ "ansible-lint", "--version" ]
