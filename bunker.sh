#!/usr/bin/env bash

# set -e

function _build() {
    local name="${1}"
    local repo_url="${2-''}"
    local packs="${3:-'all'}"

    if [[ -z "$name" ]]; then
        echo "No name specified for build. Exiting."
        exit 1
    fi

    _image
    echo "Building ${name} image for development"
    docker run --name "$name-bunker" \
                -v "${name}:/app" \
                -v /var/run/docker.sock:/var/run/docker.sock \
                "bunker" sh -c "/opt/bunker/bin/repo ${repo_url} && /opt/bunker/bin/build ${packs}"
    _commit "$name"
    docker rm "$name-bunker" --force > /dev/null
}

function _commit() {
    local name="${1}"
    local container="${2:-$name-bunker}"

    echo "Creating ${name}:latest image for development"

    # We need to override the CMD if container was started with a different command
    docker commit \
            --change='CMD ["/usr/bin/fish"]' \
            "$container" \
            "$name:latest" > /dev/null
    }

function _extract_name_from_url() {
    local url="${1}"
    if [[ "$url" =~ ^git@.*?\.git$ ]]; then
        echo "$(basename "$url" .git)"
    else
        echo "$url"
    fi
}

function _image() {
    # If DEVELOPMENT is set build the image locally, otherwise pull from Docker Hub
    if [[ -z "$DEVELOPMENT" ]]; then
        docker pull "lmendelowski/bunker:latest"
    else
        docker build -t "bunker" .
    fi
}

# Initialize an empty  repository and prepare container for development
function init() {
    local name_or_repo_url="${1}"
    local packs="${2}"

    if [[ -z "$name_or_repo_url" ]]; then
        echo "No name or repo url specified for init. Exiting."
        exit 1
    fi

    local name=$(_extract_name_from_url "$name_or_repo_url")

    if [[ "${name}" -ne "$name_or_repo_url" ]]; then
        local repo_url="$name_or_repo_url"
    else
        local repo_url=""
    fi

    _build "${name}" "${repo_url}" "${packs}"
}

function exec() {
    local name=$(_extract_name_from_url "$1")
    local cmd="${2:-/usr/bin/fish}"
    docker exec -it "$name" $cmd
}

function run() {
    local name=$(_extract_name_from_url "$1")
    local cmd="${2}"
    docker run --rm -it --name "$name" \
                -v "$name:/app" \
                -v /var/run/docker.sock:/var/run/docker.sock \
                "$name:latest" $cmd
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
