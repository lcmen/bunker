#!/usr/bin/env bash

set -e

function mkimage() {
    # If DEVELOPMENT is set build the image locally, otherwise pull from Docker Hub
    if [[ -z "$DEVELOPMENT" ]]; then
        docker pull "lmendelowski/bunker:latest"
    else
        docker build -t "bunker" .
    fi
}

function build() {
    local name="${1}"
    local repo_url="${2:-}"
    local packs="${3:-}"

    mkimage
    docker run --rm -v "$name:/app" --name "$name" "bunker" /tmp/scripts/repo.sh "$repo_url"
    docker run -v "$name:/app" --name "$name" "bunker" /tmp/packs/install.sh "$packs"
    docker commit "$name" "$name:latest"
    docker rm "$name"
    docker rmi "bunker"
}

# Initialize an empty  repository and prepare container for development
function init() {
    local name="${1}"
    local packs="${2}"

    if [[ -z "$name" ]]; then
        echo "No name specified. Exiting."
        exit 1
    fi

    if [[ -z "$packs" ]]; then
        echo "No packs specified. Exiting."
        exit 1
    fi

    build "$name" "" "$packs"
}

# Clone a repository and prepare container for development
function clone() {
    local repo_url="$1"
    local packs="${2:-}"
    local name="${3:-$(basename "$repo_url" .git)}"

    if [[ -z "$repo_url" ]]; then
        echo "No repository URL specified. Exiting."
        exit 1
    fi

    build "$name" "$repo_url" "$packs"
}

function exec() {
    local name="${1}"
    local cmd="${2:-/bin/bash}"
    docker exec -it "$name" $cmd
}

function run() {
   local name="${1}"
   local cmd="${2:-/bin/bash}"
   docker run --rm -it --name "$name"  -v "$name:/app"  "$name:latest" $cmd
}

case $1 in
    init)
        init "$2" "$3"
        ;;
    clone)
        clone "$2" "$3" "$4"
        ;;
    exec)
        exec "$2" "$3"
        ;;
    run)
        run "$2" "$3"
        ;;
    *)
        echo "Usage: $0 {init|clone|exec|run} [args...]"
        exit 1
        ;;
esac
