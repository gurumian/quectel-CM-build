# quectel-CM-build

This repository is a build wrapper for `quectel-CM` that covers source setup, build, runtime execution, and `systemd` service management.

## Overview

- Upstream: `https://github.com/Carton32/quectel-CM.git`
- Default source directory: `quectel-CM`
- Default APN: `m2m-5g-router.lguplus.co.kr`

The `Makefile` follows these rules:

- `make source` clones only when `quectel-CM` does not already exist.
- Right after clone, it runs `sed -i 's/-Werror//g' Makefile`.
- For production/runtime operation, `systemd` is recommended.

## Requirements

- Linux environment
- `make`, `git`
- `systemd` (`systemctl`)
- `sudo` privileges for service installation and execution

## Quick Start

Run from the project root:

```bash
make all
```

`make all` performs:

1. `make source` (conditional clone + remove `-Werror`)
2. `make build` (`make clean && make` inside `quectel-CM`)

## Main Targets

### Prepare Source

```bash
make source
```

- Clones `quectel-CM` and applies `sed` if missing
- Skips clone/sed if it already exists

### Build

```bash
make build
```

### Build Debian Package (Release)

```bash
make release
```

This builds a Debian package using `dpkg-deb`:

- Package name: `quectel-cm`
- Default version: `1.0.0` (override with `version=...`)
- Output: `quectel-cm_<version>_<arch>_<codename>.deb`

Examples:

```bash
make release version=1.0.1
make deb_install version=1.0.1
```

### Run Locally (Foreground)

```bash
make run
```

Override APN:

```bash
make run APN=your.apn.example
```

### Local Test in Background (nohup)

Run from inside `quectel-CM`:

```bash
sudo nohup ./quectel-CM -s m2m-5g-router.lguplus.co.kr > /tmp/quectel-CM.log 2>&1 &
tail -f /tmp/quectel-CM.log
```

Stop local background test:

```bash
sudo pkill -f '/quectel-CM -s m2m-5g-router.lguplus.co.kr'
```

If needed, verify whether it is still running:

```bash
pgrep -af quectel-CM
```

## systemd Service Management

### 1) Install service file + reload daemon

```bash
make install-service
```

### 2) Enable auto-start at boot

```bash
make enable-service
```

### 3) Start / stop / check status

```bash
make start-service
make stop-service
make status
```

Install service with a custom APN:

```bash
make install-service APN=your.apn.example
```

`make release` includes the packaged systemd unit from:

- `skel/lib/systemd/system/quectel-cm.service`

If you need a different APN in the package-installed service, edit that file before packaging.

## Clean

```bash
make clean
```

If `quectel-CM` exists, this cleans its build outputs.

## Troubleshooting

- `missing quectel-CM. run: make source`  
  Run `make source` first.
- Binary execution fails (`missing binary ...`)  
  Run `make build` again.
- Need service runtime logs  
  Use `make status` or `journalctl -u quectel-cm -e`.