#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
version=${1:-$(dpkg-parsechangelog -SVersion)}
if ! [[ $version =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
    echo "Expected a version like 0.0.4" >&2
    exit 1
fi

# Build a disposable source tree so version stamping never changes the checkout.
work=$(mktemp -d)
trap 'python3 -c "import shutil, sys; shutil.rmtree(sys.argv[1])" "$work"' EXIT
mkdir "$work/src"
cp -a build-aux data debian missing-xed-headers po src vapi meson.build "$work/src/"
(
    cd "$work/src"
    sed -i "1s/([^)]*)/($version)/" debian/changelog
    sed -i "/^project(/s/version: '[^']*'/version: '$version'/" meson.build
    sed -i "s/^Version=.*/Version=v$version/" data/restore-tabs-plugin.desktop.in
    dpkg-buildpackage -b -us -uc
)
deb="xed-restore-tabs-plugin_${version}_$(dpkg --print-architecture).deb"
cp "$work/$deb" ../
echo "Built ../$deb"
