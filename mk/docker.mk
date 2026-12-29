# Included by the Makefile of a version, which sets:
#   image          name of the image, without the account
#   test_command   run in the image; the tests directory of the image is mounted at /tests
# The name of the directory is the version, and the tag on Docker Hub.
# It has to work with GNU Make 3.81 too, the version of macOS.
.DEFAULT_GOAL := build
.NOTPARALLEL:

registry ?= docker.io/kubenoir
architectures = amd64 arm64
# pinned by digest: tags of Trivy have been replaced by an attacker before (GHSA-69fq-xp46-6x23)
TRIVY_IMAGE = aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36

# the architecture of this machine, unless it is given: make build ARCH=arm64
ARCH ?= $(shell uname -m | sed -e 's/x86_64/amd64/' -e 's/aarch64/arm64/')

version := $(notdir $(CURDIR))
name = $(registry)/$(image)
# technical tag: the image of one architecture
build_image = $(name):build-$(version)-$(ARCH)

.PHONY: build test scan push_arch publish push clean_images

build:
	docker build --pull --platform "linux/$(ARCH)" --tag "$(build_image)" .

test: build
	@label="$$(docker inspect --format '{{ index .Config.Labels "org.opencontainers.image.version" }}' "$(build_image)")"; \
	if [ "$$label" != "$(version)" ]; then \
		echo "[ERROR] $(image): the directory is $(version), but the Dockerfile has $$label: run scripts/new-version.sh" >&2; \
		exit 1; \
	fi
	docker run --rm --platform "linux/$(ARCH)" --volume "$(CURDIR)/../tests:/tests:ro" "$(build_image)" $(test_command)

# Trivy gets the image as a file: it needs neither the Docker socket nor the registry login
scan: build
	TRIVY_IMAGE="$(TRIVY_IMAGE)" ../../scripts/scan-image.sh "$(build_image)" .

# uploads what was built, without a check: the workflow and the push target run test and scan before it
push_arch:
	docker push "$(build_image)"

# joins the uploaded architectures under the version tag; the newest version gets the latest tag too
publish:
	@set -eu; \
	set -- --tag "$(name):$(version)"; \
	if [ "$$($(MAKE) --silent --no-print-directory -C .. newest)" = "$(version)" ]; then set -- "$$@" --tag "$(name):latest"; fi; \
	echo "docker buildx imagetools create $$*"; \
	docker buildx imagetools create "$$@" $(foreach arch,$(architectures),"$(name):build-$(version)-$(arch)")

# everything from this machine; the other architecture is emulated
push:
	@set -eu; \
	for arch in $(architectures); do $(MAKE) test scan ARCH="$$arch"; done; \
	for arch in $(architectures); do $(MAKE) push_arch ARCH="$$arch"; done; \
	$(MAKE) publish

clean_images:
	docker rmi --force $(foreach arch,$(architectures),"$(name):build-$(version)-$(arch)")
