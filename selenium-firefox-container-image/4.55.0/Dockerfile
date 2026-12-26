FROM python:3.14-slim-trixie

# renovate: datasource=pypi depName=selenium
ARG SELENIUM_VERSION=4.55.0
# renovate: datasource=github-releases depName=mozilla/geckodriver extractVersion=^v(?<version>.+)$
ARG GECKODRIVER_VERSION=0.37.1
ARG GECKODRIVER_SHA256_AMD64=e815130ea95983e162ae91843b48d3a3ce991735635fce83a647afde21e09f7e
ARG GECKODRIVER_SHA256_ARM64=8fd90b951422fbad5b56539fb344dff66eb3f986d615d8d6fde9f1f62dad610c

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${SELENIUM_VERSION}"

# do not let Selenium Manager download another browser or driver
ENV SE_OFFLINE=true

# the base image can be older than the security fixes of its packages, so they are upgraded here
# firefox-esr is not pinned: Debian keeps only the latest security release
RUN set -eu; \
    export DEBIAN_FRONTEND=noninteractive; \
    case "$(dpkg --print-architecture)" in \
        amd64) platform=linux64; sha256="${GECKODRIVER_SHA256_AMD64}" ;; \
        arm64) platform=linux-aarch64; sha256="${GECKODRIVER_SHA256_ARM64}" ;; \
        *) echo "Unsupported architecture" >&2; exit 1 ;; \
    esac; \
    apt-get update; \
    apt-get upgrade -y; \
    apt-get install -y --no-install-recommends ca-certificates curl firefox-esr fonts-liberation; \
    curl -fsSL -o /tmp/geckodriver.tar.gz \
        "https://github.com/mozilla/geckodriver/releases/download/v${GECKODRIVER_VERSION}/geckodriver-v${GECKODRIVER_VERSION}-${platform}.tar.gz"; \
    echo "${sha256}  /tmp/geckodriver.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/geckodriver.tar.gz --no-same-owner -C /usr/local/bin geckodriver; \
    rm -rf /tmp/geckodriver.tar.gz /var/lib/apt/lists/*

RUN pip install --no-cache-dir "selenium==${SELENIUM_VERSION}" && \
    useradd --create-home --uid 1000 selenium

USER selenium
WORKDIR /home/selenium

CMD [ "python3" ]
