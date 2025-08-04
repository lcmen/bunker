#!/bin/usr/env bash

set -e

REPO_URL=${1:-""}

if [ -z "${REPO_URL}" ]; then
    echo "No REPO_URL provided, initializing empty git repository."
    git init /app
else
    echo "Cloning repository from ${REPO_URL}."
    git clone "${REPO_URL}" /app
fi
