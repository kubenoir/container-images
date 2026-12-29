# Runs a target for every image: make build
# One image: make -C djlint-container-image build
# One version of it: make -C djlint-container-image/<version> build
.DEFAULT_GOAL := build

directories := $(patsubst %/Makefile,%,$(wildcard *-container-image/Makefile))

include mk/loop.mk

.PHONY: list
# the directory of every version: the workflow makes its jobs from this list
list:
	@for file in *-container-image/*/Makefile; do dirname "$$file"; done
