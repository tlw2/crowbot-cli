#!/bin/sh
# Run locally from the prod checkout, never on a CI runner.
set -eu
TAG=${1:?usage: sh install/sign-release.sh TAG /absolute/path/to/minisign.key}
key=${2:?provide a private key outside the repository}
case "$TAG" in v*-tlw2.*) ;; *) echo 'Expected a fork release tag' >&2; exit 1 ;; esac
cd target
for asset in crowbot-aarch64-apple-darwin crowbot-x86_64-pc-windows-msvc.exe crowbot-x86_64-unknown-linux-musl; do
    test -f "dist/$asset" && test -s "dist/$asset" && test ! -L "dist/$asset" || exit 1
done
(cd dist && sha256sum crowbot-aarch64-apple-darwin crowbot-x86_64-pc-windows-msvc.exe crowbot-x86_64-unknown-linux-musl > SHA256SUMS)
minisign -S -s "$key" -m dist/SHA256SUMS -x dist/SHA256SUMS.minisig -t "crowbot release $TAG"
public=$(sed -n 's/^keys = \["\([^"]*\)".*/\1/p' ../data/release.toml)
test -n "$public"
minisign -V -H -P "$public" -m dist/SHA256SUMS -x dist/SHA256SUMS.minisig
(cd dist && sha256sum -c SHA256SUMS)
