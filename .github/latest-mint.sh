#!/usr/bin/env bash
set -euo pipefail

# Match only the stable desktop download page. Docker Hub can also list
# development images that do not correspond to a published Mint release.
version=$(curl -fsSL --retry 3 --max-time 30 https://linuxmint.com/download.php |
    sed -nE 's#.*<title>Download Linux Mint ([0-9]+(\.[0-9]+)?) - Linux Mint</title>.*#\1#p')
if ! [[ $version =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo 'Could not identify the stable Linux Mint release on linuxmint.com/download.php' >&2
    exit 1
fi
echo "$version"
