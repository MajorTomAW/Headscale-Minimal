# Minimal Headscale Infrastructure
Smol self-hosted vpn with [Headscale](https://headscale.net/)

## Components
- [Headscale](https://headscale.net/):  VPN, users and acls
- [Headplane](https://headplane.net/):  Web-based admin interface for Headscale
- [Caddy](https://caddyserver.com/):        HTTPS Reverse proxy
- [Tailscale](https://tailscale.com/):    Clients (and maybe sidecars)

## Requirements
- Docker
- Domain and public HTTPS endpoint

## Get Started
### Development
Start
```ps
docker compose -f compose.yaml -f compose.dev.yaml up -d
```
Stop
```ps
docker compose -f compose.yaml -f compose.dev.yaml down
```