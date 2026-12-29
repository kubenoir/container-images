# Included by the Makefile of an image: runs a target for each of its versions.
.DEFAULT_GOAL := build

directories := $(patsubst %/Makefile,%,$(wildcard */Makefile))

include ../mk/loop.mk

.PHONY: newest
# the version that gets the latest tag
newest:
	@printf '%s\n' $(directories) | sort -V | tail -n 1
