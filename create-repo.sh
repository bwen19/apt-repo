#!/usr/bin/env bash
set -ex

# Create repo
[ -d repo ] || mkdir repo
for dir in conf db dists pool; do
  [ -d "repo/$dir" ] || mkdir "repo/$dir"
done

cp README.md ./repo
[ -f repo/.nojekyll ] || touch repo/.nojekyll

[ -f repo/eruhini.sources ] || cat > repo/eruhini.sources <<- EOL
Types: deb
URIs: https://bwen19.github.io/apt-repo
Suites: stable
Components: main
Signed-By: /usr/share/keyrings/eruhini-archive-stable.gpg
EOL

[ -f repo/conf/distributions ] || cat > repo/conf/distributions <<- EOL
Origin: Eruhini
Label: softwares
Suite: stable
Codename: stable
Architectures: amd64
Components: main
Description: A Debian repository for xray and vaultwarden.
SignWith: THE_REAL_GPG_PUBLIC_KEY_ID
EOL

for deb_file in ./archive/*.deb; do
    [ -f "$deb_file" ] || continue
    reprepro -b repo includedeb stable "$deb_file"
done

# Update html
XRAY_VERSION=$(reprepro -b repo --list-format '${version}\n' list stable xray)
VAULT_VERSION=$(reprepro -b repo --list-format '${version}\n' list stable vaultwarden)

sed -e "s/__XRAY_VERSION__/${XRAY_VERSION}/g" \
    -e "s/__VAULT_VERSION__/${VAULT_VERSION}/g" \
    -e "s/__BUILD_DATE__/$(date -u +%Y-%m-%d)/g" \
    index.html > repo/index.html
