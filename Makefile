SHELL := /bin/bash

PWD := $(shell pwd)
arch := $(shell dpkg --print-architecture)
codename := $(shell lsb_release -sc)

SRC_DIR := quectel-CM
REPO_URL := https://github.com/Carton32/quectel-CM.git
BIN := $(SRC_DIR)/quectel-CM
SERVICE_NAME := quectel-cm
SERVICE_FILE := /etc/systemd/system/$(SERVICE_NAME).service
APN ?= m2m-5g-router.lguplus.co.kr
deb_pkg_name := quectel-cm
version ?= 1.0.0
deb_pkg_full_name := $(deb_pkg_name)_$(version)_$(arch)_$(codename)
deb_stage := $(PWD)/$(deb_pkg_full_name)

.PHONY: all source build clean run install release deb deb_install install-service enable-service start-service stop-service status

all: source build
	@echo "[$@] completed"

source:
	@echo "[$@]"
	@if [ ! -d "$(SRC_DIR)" ]; then \
		git clone "$(REPO_URL)" "$(SRC_DIR)"; \
		sed -i 's/-Werror//g' "$(SRC_DIR)/Makefile"; \
	else \
		echo "$(SRC_DIR) already exists, skip clone/sed"; \
	fi
	@echo "[$@] completed"

build:
	@echo "[$@]"
	@if [ ! -d "$(SRC_DIR)" ]; then \
		echo "missing $(SRC_DIR). run: make source"; \
		exit 1; \
	fi
	@$(MAKE) -C "$(SRC_DIR)" clean
	@$(MAKE) -C "$(SRC_DIR)"
	@echo "[$@] completed"

clean:
	@echo "[$@]"
	@if [ -d "$(SRC_DIR)" ]; then \
		$(MAKE) -C "$(SRC_DIR)" clean; \
	fi
	@echo "[$@] completed"

run:
	@echo "[$@]"
	@if [ ! -x "$(BIN)" ]; then \
		echo "missing binary $(BIN). run: make build"; \
		exit 1; \
	fi
	@sudo "$(PWD)/$(BIN)" -s "$(APN)"

install:
	@echo "[$@]"
	@if [ ! -x "$(BIN)" ]; then \
		echo "missing binary $(BIN). run: make build"; \
		exit 1; \
	fi
	@sudo install -m 0755 "$(BIN)" /usr/local/bin/quectel-CM
	@echo "[$@] completed"

release: deb
	@echo "[$@] completed: $(deb_pkg_full_name).deb"

deb: build
	@echo "[$@]"
	@rm -rf "$(deb_stage)"
	@mkdir -p "$(deb_stage)/DEBIAN"
	@mkdir -p "$(deb_stage)/usr/local/bin"
	@sed "s/__arch__/$(arch)/g; s/__package_name__/$(deb_pkg_name)/g; s/__version__/$(version)/g" dpkg/control > "$(deb_stage)/DEBIAN/control"
	@install -m 0755 "$(BIN)" "$(deb_stage)/usr/local/bin/quectel-CM"
	@if [ -d skel ]; then \
		rsync -a skel/ "$(deb_stage)/"; \
	fi
	@dpkg-deb --build --root-owner-group "$(deb_stage)"
	@rm -rf "$(deb_stage)"
	@echo "[$@] completed: $(deb_pkg_full_name).deb"

deb_install: deb
	@echo "[$@]"
	@sudo dpkg -i "$(deb_pkg_full_name).deb"
	@echo "[$@] completed"

install-service:
	@echo "[$@]"
	@if [ ! -x "$(BIN)" ]; then \
		echo "missing binary $(BIN). run: make build"; \
		exit 1; \
	fi
	@printf '%s\n' \
		'[Unit]' \
		'Description=Quectel CM modem dialer' \
		'After=network-online.target' \
		'Wants=network-online.target' \
		'' \
		'[Service]' \
		'Type=simple' \
		'WorkingDirectory=$(PWD)/$(SRC_DIR)' \
		'ExecStart=$(PWD)/$(BIN) -s $(APN)' \
		'Restart=on-failure' \
		'RestartSec=3' \
		'' \
		'[Install]' \
		'WantedBy=multi-user.target' | sudo tee "$(SERVICE_FILE)" >/dev/null
	@sudo systemctl daemon-reload
	@echo "[$@] completed"

enable-service: install-service
	@echo "[$@]"
	@sudo systemctl enable "$(SERVICE_NAME)"
	@echo "[$@] completed"

start-service:
	@echo "[$@]"
	@sudo systemctl start "$(SERVICE_NAME)"
	@echo "[$@] completed"

stop-service:
	@echo "[$@]"
	@sudo systemctl stop "$(SERVICE_NAME)"
	@echo "[$@] completed"

status:
	@echo "[$@]"
	@sudo systemctl status "$(SERVICE_NAME)" --no-pager
