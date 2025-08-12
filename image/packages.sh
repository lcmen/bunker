#!/usr/bin/env bash

set -e

# Install required packages
# apt update && apt install -y \
#     build-essential \
#     git \
#     htop \
#     fish \
#     jq \
#     libffi-dev \
#     libpq-dev \
#     libssl-dev \
#     libxml2-dev \
#     libxslt1-dev \
#     libyaml-dev \
#     libvips-dev \
#     mysql-client \
#     postgresql-client \
#     software-properties-common \
#     sqlite3 \
#     sudo \
#     tmux \
#     wget

apt update && apt install -y \
    fish \
    wget \
    sudo

curl -sSL https://get.docker.com/ | sh

apt clean
apt autoremove -y
