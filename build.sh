#!/usr/bin/env bash
# build.sh: makes dist/automatio-1.0.0.tar.gz for pkg install
set -euo pipefail
cd "$(dirname "$0")"
version=$(sed -n 's/^Version: //p' DESCRIPTION)
mkdir -p "dist/automatio-$version"
cp -r COPYING DESCRIPTION INDEX NEWS README.md inst "dist/automatio-$version/"
tar czf "dist/automatio-$version.tar.gz" -C dist "automatio-$version"
