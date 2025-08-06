#!/usr/bin/env bash

set -e

# Configure init scripts

mkdir -p /etc/my_init.d

ln -s /opt/bunker/bin/permissions /etc/my_init.d/01-permissions
