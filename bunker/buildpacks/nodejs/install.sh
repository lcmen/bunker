#!/usr/bin/env bash

set -e

arch=$(dpkg --print-architecture)
tarball="/tmp/nodejs.txz"
version="${1:-24.5.0}"
version=$([[ "$version" == "latest" ]] && echo "24.5.0" || echo "$version")

echo "-----> Installing Node.js: version=${version} arch=${arch}"

wget "https://nodejs.org/download/release/v24.5.0/node-v${version}-linux-${arch}.tar.xz" \
    --progress=bar \
    --quiet \
    --show-progress \
    -O "${tarball}"

mkdir -p $HOME/nodejs
tar xfJ $tarball --strip-components=1 -C $HOME/nodejs &>/dev/null

mkdir -p ${HOME}/.profile.d/
echo 'export PATH="$HOME/nodejs/bin:$PATH"' > $HOME/.profile.d/nodejs.sh
chmod +x ${HOME}/.profile.d/nodejs.sh

source ${HOME}/.profile.d/nodejs.sh

if [[ -f yarn.lock ]] then
  echo "-----> Installing Yarn"
  npm install --global yarn
  echo "-----> Installing Yarn dependencies"
  yarn install
elif [[ -f package-lock.json ]] then
  echo "-----> Installing npm dependencies"
  npm install --prefer-offline --no-audit --progress=false
fi
