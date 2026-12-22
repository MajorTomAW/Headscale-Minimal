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

# start requires to run setup first
# to identify this, we check if a db has already been created
db_path="data/$env/headscale/db.sqlite"
if [[ ! -s "$db_path" ]]; then
    echo "No databse found at $db_path. Use setup.sh for fresh deployment"
    exit 1
fi

# actually start headscale
compose up -d --wait --wait-timeout 60 headscale

# start the remaining containers
compose exec -T headscale headscale policy get >/dev/null
compose up -d --wait --wait-timeout 60

echo "Headscale started successfully for $env !!"