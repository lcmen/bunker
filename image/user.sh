#!/usr/bin/env bash

set -e

# Delete the default user (occuping UID 1000)
userdel ubuntu

# Create a new user and group
groupadd --gid 1000 developer
useradd --uid 1000 --create-home --shell /usr/bin/fish --gid developer developer

# Add user to docker
usermod -aG docker developer

# Add user to sudo
echo "developer ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/developer
chmod 0440 /etc/sudoers.d/developer

# Create .profile.d directory
mkdir -p /home/developer/.profile.d/
chown developer:developer -R /home/developer/.profile.d/
