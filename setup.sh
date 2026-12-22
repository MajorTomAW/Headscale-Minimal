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
# and make sure we don't accidentally override policy
db_path="data/$env/headscale/db.sqlite"
running_containers=$(compose ps --status running -q)

if [[ -e "$db_path" || -L "$db_path" || -n "$running_containers" ]]; then
    echo "It appears you already ran setup before. Use start.sh or make sure to clean everything up before running setup again"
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
compose exec -T headscale headscale policy get >/dev/null
compose up -d --wait --wait-timeout 60

echo "Headscale setup completed for $env. Good job !!"
