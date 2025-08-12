#!/usr/bin/env bash

set -e

# Check if .node-version file exists
if [ -f .node-version ]; then
    node_version=$(cat .node-version)
    echo "Node.js detected: $node_version"
    exit 0
fi

# Check if package.json exists
if [ -f package.json ]; then
    node_version=$(cat package.json | grep -E '"node":\s*"([^"]+)"' | cut -d "\"" -f2 | head -n 1)
    if [ -z "$node_version" ]; then
        node_version=$(cat package.json | grep -E '"engines":\s*{[^}]*"node":\s*"([^"]+)"' | cut -d "\"" -f4 | head -n 1)
    fi
    echo "Node.js detected: $node_version"
    exit 0
fi

exit 1
