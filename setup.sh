#!/usr/bin/env bash

# extract env (pro/dev) then drop it
env=$1
shift

compose() {
    docker compose -f compose.yaml -f compose."$env".yaml "$@"
}

# abort when anything fails
set -euo pipefail

# start at root dir
cd "$(dirname "$0")"

# check if containers are already running
running_containers=$(compose ps --status running -q)
if [ -n "$running_containers" ]; then
    echo "Container already running, aborting..."
    exit 1
fi

# actually start headscale
compose up -d --wait --wait-timeout 60 headscale

# apply initial policy file
compose exec -T headscale headscale policy set \
    --file /bootstrap/initial.hujson

# start the remaining containers
compose up -d
