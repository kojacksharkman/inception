FROM debian:bookworm

# Install NGINX and OpenSSL using no-install-recommends
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Create directory for SSL certificates
RUN mkdir -p /etc/nginx/ssl

# Generate Self-Signed SSL Certificate using OpenSSL non-interactively
RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/inception.key \
    -out /etc/nginx/ssl/inception.crt \
    -subj "/C=MA/ST=Benguerir/L=Benguerir/O=42/OU=1337/CN=hoel-moss.42.fr"

# Copy custom NGINX configuration
COPY conf/nginx.conf /etc/nginx/conf.d/default.conf

# Expose HTTPS port 443
EXPOSE 443

# Run NGINX in foreground as PID 1
CMD ["nginx", "-g", "daemon off;"]