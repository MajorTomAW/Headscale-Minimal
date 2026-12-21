#!/usr/bin/env bash

compose() {
    HEADSCALE_ENV="$env" docker compose \
        --env-file ".env.$env" \
        -f compose.yaml \
        -f compose."$env".yaml \
        "$@"
}



# abort when anything fails
set -euo pipefail

# extract env (prod/dev) then drop it
env=${1:-}

# make sure valid env was passed
if [[ "$env" != "dev" && "$env" != "prod" ]]; then
    echo "No valid environment was passed '$0'. Use either [dev/prod]"
    exit 1
fi

# start at root dir
cd "$(dirname "$0")"

# validate compose config
compose config -q

# check if containers are already running
running_containers=$(compose ps --status running -q)
if [ -n "$running_containers" ]; then
    echo "Container already running, aborting..."
    exit 1
fi

# actually start headscale
compose up -d --wait --wait-timeout 60 headscale

echo "Headscale is healthy, applying initial policy..."

# apply initial policy file
compose exec -T headscale headscale policy set \
    --file /bootstrap/initial-policy.hujson

echo "Starting the remaining containers..."

# start the remaining containers
compose up -d

echo "Headscale setup completed for $env. Good job !!"
