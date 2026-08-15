#!/bin/bash
set -e

# Generate the SSL certificate dynamically using the domain name
if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    echo "Generating SSL certificate for ${DOMAIN_NAME}..."
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=MA/ST=Benguerir/L=Benguerir/O=42/OU=1337/CN=${DOMAIN_NAME}" >/dev/null 2>&1
fi

# Replace the placeholder in nginx.conf with the actual domain name
sed -i "s/__DOMAIN_NAME__/${DOMAIN_NAME}/g" /etc/nginx/conf.d/default.conf

echo "Starting NGINX..."
# Execute the main NGINX process in the foreground
exec nginx -g "daemon off;"
