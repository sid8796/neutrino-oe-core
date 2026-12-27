#!/usr/bin/make -f

MACHINE ?= formuler3
BUILD_DIR ?= $(CURDIR)/build/$(MACHINE)
PYTHON ?= python3
IMAGE_TARGET ?= ni-formuler-image
FEED_TARGET ?= package-index
EXTRA_LAYERS ?=
SETUP_ARGS ?=

.DEFAULT_GOAL := help
.PHONY: all help init submodules image feed

all: image

help:
	@echo 'Usage: MACHINE=<model> make image|feed'
	@echo 'Optional: BUILD_DIR=... IMAGE_TARGET=... FEED_TARGET=... EXTRA_LAYERS="..."'
	@echo '  image  Configure the build and build $(IMAGE_TARGET)'
	@echo '  feed   Configure the build and run $(FEED_TARGET)'

submodules:
	git submodule sync --recursive
	git submodule update --init --recursive

init: submodules
	@if [ ! -f "$(BUILD_DIR)/conf/local.conf" ]; then \
		$(PYTHON) scripts/setup.py --machine "$(MACHINE)" --build-dir "$(BUILD_DIR)" $(SETUP_ARGS); \
	fi
	@for layer in $(EXTRA_LAYERS); do \
		if [ ! -d "$$layer" ]; then echo "Layer not found: $$layer" >&2; exit 2; fi; \
		if ! grep -Fq "$$layer" "$(BUILD_DIR)/conf/bblayers.conf"; then \
			echo "BBLAYERS += \"$$layer\"" >> "$(BUILD_DIR)/conf/bblayers.conf"; \
		fi; \
	done

image: init
	@bash -c 'source scripts/env.sh "$(BUILD_DIR)" && bitbake "$(IMAGE_TARGET)"'

feed: init
	@bash -c 'source scripts/env.sh "$(BUILD_DIR)" && bitbake "$(FEED_TARGET)"'

