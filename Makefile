SHELL = /bin/sh
current-dir := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

# Default options
gpu = false
mp3output = false

.DEFAULT_GOAL := help

.PHONY:
init:
ifeq ($(gpu), true)
  docker-gpu-option = --gpus all
endif
ifeq ($(mp3output), true)
  mp3-option = true
else
  mp3-option = false
endif

# Construct commands
docker-run-command = docker run --rm -i \
	--name=bs-roformer-multi \
	--user $(shell id -u):$(shell id -g) \
	$(docker-gpu-option) \
	-v $(current-dir)input:/data/input \
	-v $(current-dir)output:/data/output \
	bs-roformer-multi:latest

run-command = "/run.sh \"$(track)\" \"$(mp3-option)\""

.PHONY:
.SILENT:
help: ## Display available targets
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {sub("\\\\n",sprintf("\n%22c"," "), $$2);printf " \033[36m%-20s\033[0m  %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY:
.SILENT:
run: init build ## Run bs-roformer-infer to split the specified track in the input folder
	$(docker-run-command) $(run-command)

.PHONY:
.SILENT:
run-interactive: init build ## Run the docker container interactively
	$(docker-run-command) /bin/bash

.PHONY:
.SILENT:
build: ## Build the docker image which supports CPU only or Nvidia CUDA
	docker build -t bs-roformer-multi:latest .
