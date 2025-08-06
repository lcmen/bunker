#!/usr/bin/env bash

set -e

arch=$(dpkg --print-architecture)
tarball="/tmp/packs/ruby.tgz"
version="${1:-3.4.2}"

wget "https://heroku-buildpack-ruby.s3.us-east-1.amazonaws.com/heroku-24/${arch}/ruby-${version}.tgz" "$tarball"

mkdir -p $HOME/ruby
tar xfz $tarball -C $HOME/ruby &>/dev/null

mkdir -p ${HOME}/.profile.d
echo 'export PATH="$HOME/ruby/bin:$PATH"' > $HOME/.profile.d/ruby.sh

source ${HOME}/.profile.d/ruby.sh

if [[ -f Gemfile ]] then
    bundle install --jobs=4 --retry=3
fi
