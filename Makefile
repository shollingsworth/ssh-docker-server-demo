export SHELL := /bin/bash

run:
	docker compose up --build

.PHONY: all clean test
