FROM python:3.14-slim-trixie

# renovate: datasource=pypi depName=selenium
ARG SELENIUM_VERSION=4.55.0
# Chrome for Testing: the browser and chromedriver always share the same version
# renovate: datasource=custom.chrome-for-testing depName=chrome-for-testing versioning=loose
ARG CHROME_VERSION=159.0.8154.112

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${SELENIUM_VERSION}"

# do not let Selenium Manager download another browser or driver
ENV SE_OFFLINE=true

# the base image can be older than the security fixes of its packages, so they are upgraded here
RUN set -eu; \
    export DEBIAN_FRONTEND=noninteractive; \
    case "$(dpkg --print-architecture)" in \
        amd64) platform=linux64 ;; \
        arm64) platform=linux-arm64 ;; \
        *) echo "Unsupported architecture" >&2; exit 1 ;; \
    esac; \
    base="https://storage.googleapis.com/chrome-for-testing-public/${CHROME_VERSION}/${platform}"; \
    apt-get update; \
    apt-get upgrade -y; \
    apt-get install -y --no-install-recommends ca-certificates curl unzip fonts-liberation; \
    for name in chrome chromedriver; do \
        curl -fsSL -o /tmp/archive.zip "${base}/${name}-${platform}.zip"; \
        unzip -q /tmp/archive.zip -d /opt; \
        rm /tmp/archive.zip; \
    done; \
    while read -r dep; do \
        apt-get satisfy -y --no-install-recommends "${dep}" < /dev/null; \
    done < "/opt/chrome-${platform}/deb.deps"; \
    ln -s "/opt/chrome-${platform}/chrome" /usr/local/bin/google-chrome; \
    ln -s "/opt/chromedriver-${platform}/chromedriver" /usr/local/bin/chromedriver; \
    rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir "selenium==${SELENIUM_VERSION}" && \
    useradd --create-home --uid 1000 selenium

USER selenium
WORKDIR /home/selenium

CMD [ "python3" ]
