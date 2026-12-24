![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/grpcurl-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/grpcurl-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/grpcurl-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/grpcurl-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/grpcurl-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>grpcurl for Debian
   </p>
</h1>
<p align="center">
 grpcurl is like cURL, but for gRPC: a command-line tool for listing, describing and calling the services of a gRPC server.
</p>

# grpcurl for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [grpcurl](https://github.com/fullstorydev/grpcurl/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- armhf (32-bit ARM, hard float) - All distributions
- ppc64el (POWER, little endian) - All distributions
- s390x (IBM Z) - All distributions
- i386 (32-bit x86) - Debian only (Ubuntu has no i386 release)
- armel (32-bit ARM, soft float) - Debian only (Ubuntu has no armel port)

armhf uses upstream's ARMv6 build, so it also runs on Raspberry Pi OS on the
ARMv6 boards (Pi 1, Zero); armel uses upstream's ARMv5 build. Upstream publishes
no riscv64 or loong64 Linux binaries, so those architectures are not available.

The package keeps the name of upstream's own `.deb` (`grpcurl`) and installs
the same single file, `/usr/bin/grpcurl`, so it upgrades an install of
upstream's package in place. `grpcurl` is a statically linked Go binary. Its
only dependency is `ca-certificates`, for TLS connections to gRPC servers.

grpcurl has no Debian or Ubuntu package.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the grpcurl source code, see
[grpcurl](https://github.com/fullstorydev/grpcurl/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-grpcurl-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-grpcurl-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/grpcurl-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y grpcurl
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/grpcurl-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <grpcurl_version> <build_version> <architecture>
# Example: ./build.sh 1.9.4 1 arm64
```

### Build for all architectures
```sh
./build.sh <grpcurl_version> <build_version> all
# Example: ./build.sh 1.9.4 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, i386, armhf, armel, ppc64el, s390x)

## Disclaimer

- This repo is not open for issues related to grpcurl. This repo is only for _unofficial_ Debian packaging.
