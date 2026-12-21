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

### Testing (dev)

Keep [/config/dev](config/dev) immutable and use it for testing only.
To run and verify the containers, start ``setup_dev.sh`` which hosts headscale local only.

### Production

Go into [/config/prod](config/prod) and configure the ``Caddyfile`` and both headplane and headscale ``config.yaml`` to your needs.
Run ``setup_prod.sh`` to start the containers