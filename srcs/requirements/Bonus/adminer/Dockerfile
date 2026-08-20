FROM debian:bookworm

# Install PHP 8.2 CLI, MySQLi extension, Curl, and CA Certificates
RUN apt-get update && apt-get install -y --no-install-recommends \
    php8.2-cli \
    php8.2-mysqli \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create working directory for Adminer
RUN mkdir -p /var/www/adminer

# Download stable Adminer PHP file
RUN curl -L https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php -o /var/www/adminer/index.php

# Copy entrypoint script
COPY tools/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

WORKDIR /var/www/adminer

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
