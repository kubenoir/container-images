FROM python:3.14-slim-trixie

# renovate: datasource=pypi depName=djlint
ARG DJLINT_VERSION=1.54.11

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${DJLINT_VERSION}"

# the base image can be older than the security fixes of its packages, so they are upgraded here
RUN export DEBIAN_FRONTEND=noninteractive && \
    apt-get update && \
    apt-get upgrade -y && \
    rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir "djlint==${DJLINT_VERSION}" && \
    useradd --create-home --uid 1000 djlint

USER djlint
WORKDIR /home/djlint

CMD [ "djlint", "--version" ]
