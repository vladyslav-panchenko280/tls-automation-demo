# TLS Automation Demo

Automated TLS certificate management using acme.sh, Pebble, Docker, and nginx.

## Structure

```
├── docker-compose.yml   # Services (pebble, acme, nginx)
├── nginx.conf           # Nginx config (auto-generated)
├── setup.sh             # Setup script
├── .env.example         # Environment template
└── html/                # Static website files
```

## Quick Start

1. **Configure environment**

   ```bash
   cp .env.example .env
   # Edit .env with your domain and email
   ```

2. **Run setup**

   ```bash
   ./setup.sh
   ```

   This will:
   - Start all containers
   - Issue certificate via Pebble (local ACME server)
   - Configure nginx with HTTPS
   - Restart nginx

3. **Test**

   ```bash
   curl -k https://localhost
   ```

## Commands

```bash
# Start services
docker compose up -d

# Check certificate status
docker exec acme acme.sh --list

# View logs
docker compose logs -f

# Restart
docker compose down && docker compose up -d
```

## Notes

- Pebble accepts any domain (no real DNS needed)
- Use `-k` with curl (self-signed Pebble CA)
- For production: replace Pebble with Let's Encrypt server
