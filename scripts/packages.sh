#!/usr/bin/env bash

set -e

apt-get update && apt-get install -y \
    build-essential \
    git \
    htop \
    jq \
    libffi-dev \
    libpq-dev \
    libssl-dev \
    libxml2-dev \
    libxslt1-dev \
    libyaml-dev \
    libvips-dev \
    mysql-client \
    postgresql-client \
    software-properties-common \
    sqlite3 \
    sudo \
    tmux \
    wget

apt-get clean

rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
