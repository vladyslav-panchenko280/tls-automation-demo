#!/bin/bash
set -e

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
else
    echo "Error: .env file not found. Copy .env.example to .env and configure it."
    exit 1
fi

if [ -z "$DOMAIN" ] || [ -z "$LETSENCRYPT_EMAIL" ]; then
    echo "Error: DOMAIN and LETSENCRYPT_EMAIL must be set in .env"
    exit 1
fi

# Clean up
docker compose down 2>/dev/null || true
rm -rf nginx.conf 2>/dev/null || true

# Generate initial nginx.conf (HTTP only)
echo "Generating nginx.conf..."
cat > nginx.conf << 'EOF'
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    server {
        listen 80;
        root /usr/share/nginx/html;
        index index.html;
    }
}
EOF

echo "Starting containers..."
docker compose up -d

echo "Waiting for Pebble..."
sleep 5

echo "Registering with Pebble..."
docker exec acme acme.sh --register-account \
    --server https://pebble:14000/dir \
    --insecure

echo "Issuing certificate for $DOMAIN..."
docker exec acme acme.sh --issue -d "$DOMAIN" \
    --server https://pebble:14000/dir \
    --insecure \
    --standalone

# Generate HTTPS nginx.conf
echo "Enabling HTTPS..."
cat > nginx.conf << EOF
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    server {
        listen 80;
        return 301 https://\$host\$request_uri;
    }

    server {
        listen 443 ssl http2;

        ssl_certificate /certs/${DOMAIN}_ecc/fullchain.cer;
        ssl_certificate_key /certs/${DOMAIN}_ecc/${DOMAIN}.key;
        ssl_protocols TLSv1.2 TLSv1.3;

        root /usr/share/nginx/html;
        index index.html;
    }
}
EOF

docker compose restart nginx

echo ""
echo "Done! https://localhost (-k for curl)"
