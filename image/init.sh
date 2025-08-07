#!/usr/bin/env bash

set -e

# Configure init scripts

mkdir -p /etc/my_init.d

ln -s /opt/bunker/init/permissions /etc/my_init.d/01-permissions
ln -s /opt/bunker/init/wrappers /etc/my_init.d/02-wrappers
