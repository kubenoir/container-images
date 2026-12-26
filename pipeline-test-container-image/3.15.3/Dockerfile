ARG PYTHON_VERSION=3.15.3

FROM python:${PYTHON_VERSION}-slim-trixie

ARG PYTHON_VERSION

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${PYTHON_VERSION}"

COPY requirements.txt /opt/pipeline-test/requirements.txt

# the base image can be older than the security fixes of its packages, so they are upgraded here
# stays root: the test jobs work with git in a checkout that belongs to root
RUN set -eu; \
    export DEBIAN_FRONTEND=noninteractive; \
    apt-get update; \
    apt-get upgrade -y; \
    apt-get install -y --no-install-recommends git docker-cli docker-compose; \
    rm -rf /var/lib/apt/lists/*; \
    pip install --no-cache-dir --root-user-action=ignore -r /opt/pipeline-test/requirements.txt

CMD [ "pytest", "--version" ]
