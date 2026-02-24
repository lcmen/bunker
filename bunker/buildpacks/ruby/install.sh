#!/usr/bin/env bash

set -e

arch=$(dpkg --print-architecture)
tarball="/tmp/ruby.tgz"
version="${1:-3.4.2}"
version=$([[ "$version" == "latest" ]] && echo "3.4.2" || echo "$version")

echo "-----> Installing Ruby: version=${version} arch=${arch}"

wget "https://heroku-buildpack-ruby.s3.us-east-1.amazonaws.com/heroku-24/${arch}/ruby-${version}.tgz" \
    --progress=bar \
    --quiet \
    --show-progress \
    -O "${tarball}"

mkdir -p $HOME/ruby
tar xfz $tarball -C $HOME/ruby &>/dev/null

mkdir -p ${HOME}/.profile.d/
echo 'export PATH="$HOME/ruby/bin:$PATH"' > $HOME/.profile.d/ruby.sh
chmod +x ${HOME}/.profile.d/ruby.sh

source ${HOME}/.profile.d/ruby.sh

if [[ -f Gemfile ]] then
    echo "-----> Installing Ruby gems"
    bundle install --jobs=4 --retry=3
fi
