FROM debian:bookworm

# Install NGINX and OpenSSL using no-install-recommends
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Create directory for SSL certificates
RUN mkdir -p /etc/nginx/ssl

# Copy custom NGINX configuration
COPY conf/nginx.conf /etc/nginx/conf.d/default.conf

# Copy entrypoint script
COPY tools/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Expose HTTPS port 443
EXPOSE 443

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]