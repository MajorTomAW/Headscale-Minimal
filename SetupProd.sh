#!/user/bin/env bash

compose() {
    docker compose -f compose.yaml -f compose.prod.yaml "$@"
}

# abort when anything fails
set -euo pipefail

# start at root dir
cd "$(dirname "$0")/.."

# check if not alredy running
if [-n "$(compose ps --status running -q)"]; then
    echo "Container aleady running, aborting..."
    exit 1
fi

# actually start headscale
compose up -d --wait --wait-timeout 60 headscale

# apply initial policy file
compose exec -T headscale headscale policy set \
    --file /bootstrap/initial.hujson

# start the remaining containers
compose up -d