#!/usr/bin/env bash

set -e

# Check if .ruby-version file exists
if [ -f .ruby-version ]; then
    ruby_version=$(cat .ruby-version)
    echo "Ruby detected: $ruby_version"
    exit 0
fi

# Check if Gemfile exists
if [ -f Gemfile ]; then
    ruby_version=$(cat Gemfile | grep -E 'ruby\s"([^"]+)"' | cut -d "\"" -f2 | head -n 1)
    echo "Ruby detected: $ruby_version"
    exit 0
fi

exit 1
