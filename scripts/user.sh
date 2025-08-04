#!/usr/bin/env bash

set -e

# Create a new user and group
groupadd --gid 1000 developer
useradd --uid 1000 --create-home --shell /bin/bash --gid developer developer

# Add user to sudo
echo "developer ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/developer
chmod 0440 /etc/sudoers.d/developer
