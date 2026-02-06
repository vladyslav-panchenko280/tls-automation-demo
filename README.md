# ACME TLS Automation Demo

Automated TLS certificate management using the ACME protocol (RFC 8555) with acme.sh, Pebble, Docker, and nginx.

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

## How It Works

```
┌─────────┐    1. Request cert    ┌─────────┐
│  acme   │ ─────────────────────▶│ Pebble  │
│  (client)│                      │ (ACME CA)│
└─────────┘◀───────────────────── └─────────┘
               2. Return cert

┌─────────┐    3. Serve HTTPS     ┌─────────┐
│  nginx  │ ◀────────────────────│  User   │
│         │    (uses cert)        │         │
└─────────┘                       └─────────┘
```

**ACME Protocol (RFC 8555):**

ACME (Automatic Certificate Management Environment) is an IETF standard protocol that automates certificate issuance and renewal. Defined in [RFC 8555](https://datatracker.ietf.org/doc/html/rfc8555), it enables:

- Automated domain validation (HTTP-01, DNS-01, TLS-ALPN-01 challenges)
- Machine-to-machine certificate requests without manual intervention
- Standardized interaction between clients and Certificate Authorities

**Flow:**

1. Client (acme.sh) requests certificate from CA (Pebble)
2. CA validates domain ownership (skipped with `PEBBLE_VA_ALWAYS_VALID=1`)
3. CA issues signed certificate
4. Client saves cert to shared volume (`certs:/`)
5. Nginx reads cert from volume and serves HTTPS

**Auto-renewal:**

- `acme.sh daemon` checks certs daily
- Renews 30 days before expiration
- New cert saved to same volume path
- Nginx needs restart to load new cert
