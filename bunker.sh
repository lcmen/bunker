#!/usr/bin/env bash

# set -e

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
    local repo_url="${2-''}"
    local packs="${3:-''}"

    if [[ -z "$name" ]]; then
        echo "No name specified for build. Exiting."
        exit 1
    fi

    mkimage
    docker run --name "$name-bunker" \
        -v "${name}:/app" \
        -v /var/run/docker.sock:/var/run/docker.sock \
        "bunker" sh -c "/opt/bunker/bin/repo ${repo_url} && /opt/bunker/bin/build ${packs}"
    commit "$name"
    docker rm "$name-bunker" --force
}

function commit() {
    local name="${1}"
    local container="${2:-$name-bunker}"

    echo "Creating ${name}:latest image for development"
    docker commit \
        --change='CMD ["/usr/bin/fish"]' \
        "$container" \
        "$name:latest"
}

# Initialize an empty  repository and prepare container for development
function init() {
    local name_or_repo_url="${1}"
    local packs="${2}"

    if [[ -z "$name_or_repo_url" ]]; then
        echo "No name specified for init. Exiting."
        exit 1
    fi

    if [[ "$name_or_repo_url" =~ ^git@.*?\.git$ ]]; then
        local name="$(basename "$name_or_repo_url" .git)"
        local repo_url="$name_or_repo_url"
    else
        local name="$name_or_repo_url"
    fi

    echo "Initializing bunker for ${name}"

    build "${name}" "${repo_url}" "${packs}"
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
   local cmd="${2}"
   docker run -it --name "$name" \
       -v "$name:/app" \
       -v /var/run/docker.sock:/var/run/docker.sock \
       "$name:latest" $cmd
   local status=$?
   if [[ $status -eq 127 ]]; then
       commit $name $name
   fi
   docker rm "$name" --force
}

case $1 in
    init)
        init "$2" "$3"
        ;;
    exec)
        exec "$2" "$3"
        ;;
    run)
        run "$2" "$3"
        ;;
    *)
        echo "Usage: $0 {init|exec|run} [args...]"
        exit 1
        ;;
esac
