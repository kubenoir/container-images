FROM debian:13-slim

# renovate: datasource=github-releases depName=hashicorp/terraform extractVersion=^v(?<version>.+)$
ARG TERRAFORM_VERSION=1.17.3
ARG TERRAFORM_SHA256_AMD64=c020da3e2b9e6ab1484119034bfe4233aa2b1669fc10e2455edded020ccd0510
ARG TERRAFORM_SHA256_ARM64=f776c79bfd8ab9c2ddef36a2a2c27b8b44f9cd0ab56f7e6ce1e39e5884a985db
# renovate: datasource=github-releases depName=gruntwork-io/terragrunt extractVersion=^v(?<version>.+)$
ARG TERRAGRUNT_VERSION=1.2.4
ARG TERRAGRUNT_SHA256_AMD64=333353b0cf5de257062f8794028f6dafe3c321782776b3ae8462954afa740bf7
ARG TERRAGRUNT_SHA256_ARM64=4dcd248653a7570030e2c8ef9df81473ed0fb22854cc792a39710a43567d5539
# renovate: datasource=github-releases depName=terraform-linters/tflint extractVersion=^v(?<version>.+)$
ARG TFLINT_VERSION=0.66.0
ARG TFLINT_SHA256_AMD64=22be11cadc25cd02401e94c0ccc91aa63467debb8485c2a755d98f4c0a9d1e2e
ARG TFLINT_SHA256_ARM64=1105a0a5ddee7cdac7957a3475571a946b839192ea1bc0c722c6c4686001067e
# renovate: datasource=github-tags depName=aws/aws-cli
ARG AWS_CLI_VERSION=2.44.11
ARG AWS_CLI_SHA256_AMD64=0a301c0340efc9c099938a41205bd11c29df8e130716497551e6d69a0c41ff4b
ARG AWS_CLI_SHA256_ARM64=663700dbba5c4ec99927bf5b05e136d57f58914f5cf19df19837a0b567d5064b

LABEL org.opencontainers.image.source="https://github.com/kubenoir/container-images" \
      org.opencontainers.image.version="${TERRAFORM_VERSION}-terragrunt${TERRAGRUNT_VERSION}"

# Terragrunt looks for OpenTofu first
ENV TG_TF_PATH=terraform

# the base image can be older than the security fixes of its packages, so they are upgraded here
RUN set -eu; \
    export DEBIAN_FRONTEND=noninteractive; \
    arch="$(dpkg --print-architecture)"; \
    case "${arch}" in \
        amd64) aws_arch=x86_64; terraform_sha="${TERRAFORM_SHA256_AMD64}"; terragrunt_sha="${TERRAGRUNT_SHA256_AMD64}"; \
            tflint_sha="${TFLINT_SHA256_AMD64}"; aws_sha="${AWS_CLI_SHA256_AMD64}" ;; \
        arm64) aws_arch=aarch64; terraform_sha="${TERRAFORM_SHA256_ARM64}"; terragrunt_sha="${TERRAGRUNT_SHA256_ARM64}"; \
            tflint_sha="${TFLINT_SHA256_ARM64}"; aws_sha="${AWS_CLI_SHA256_ARM64}" ;; \
        *) echo "Unsupported architecture" >&2; exit 1 ;; \
    esac; \
    apt-get update; \
    apt-get upgrade -y; \
    apt-get install -y --no-install-recommends ca-certificates curl git openssh-client unzip; \
    mkdir /tmp/tools; \
    cd /tmp/tools; \
    curl -fsSL -o terraform.zip "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${arch}.zip"; \
    curl -fsSL -o terragrunt "https://github.com/gruntwork-io/terragrunt/releases/download/v${TERRAGRUNT_VERSION}/terragrunt_linux_${arch}"; \
    curl -fsSL -o tflint.zip "https://github.com/terraform-linters/tflint/releases/download/v${TFLINT_VERSION}/tflint_linux_${arch}.zip"; \
    curl -fsSL -o aws.zip "https://awscli.amazonaws.com/awscli-exe-linux-${aws_arch}-${AWS_CLI_VERSION}.zip"; \
    printf '%s  %s\n' "${terraform_sha}" terraform.zip "${terragrunt_sha}" terragrunt "${tflint_sha}" tflint.zip "${aws_sha}" aws.zip > SHA256SUMS; \
    sha256sum -c SHA256SUMS; \
    unzip -q terraform.zip terraform -d /usr/local/bin; \
    unzip -q tflint.zip tflint -d /usr/local/bin; \
    install -m 0755 terragrunt /usr/local/bin/terragrunt; \
    unzip -q aws.zip; \
    ./aws/install; \
    cd /; \
    rm -rf /tmp/tools /var/lib/apt/lists/*; \
    useradd --create-home --uid 1000 terragrunt

USER terragrunt
WORKDIR /home/terragrunt

CMD [ "terragrunt", "--version" ]
