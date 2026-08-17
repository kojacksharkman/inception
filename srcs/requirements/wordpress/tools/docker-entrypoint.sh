#!/bin/bash
set -e

# Read sensitive passwords from Docker Secrets files
DB_PASSWORD=$(cat /run/secrets/db_password | tr -d '\r\n')
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password | tr -d '\r\n')
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password | tr -d '\r\n')

# Target directory for WordPress site files
mkdir -p /var/www/html
cd /var/www/html

# Wait for MariaDB to become reachable and authenticated on port 3306
echo "Waiting for MariaDB database connection..."
while ! mariadb -h mariadb -u "${MYSQL_USER}" -p"${DB_PASSWORD}" "${MYSQL_DATABASE}" -e "SELECT 1;" >/dev/null 2>&1; do
    sleep 1
done
echo "MariaDB is up and accepting connections!"

# Download and install WordPress core if not already installed
if [ ! -f "wp-config.php" ]; then
    echo "Downloading WordPress core files via WP-CLI..."
    wp core download --allow-root

    echo "Creating wp-config.php..."
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root

    echo "Installing WordPress core site and administrator account..."
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root

    echo "Creating second non-admin user account..."
    wp user create \
        "${WP_USER}" \
        "${WP_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=author \
        --allow-root

    echo "WordPress initial installation completed successfully."
fi

# Ensure correct file permissions for NGINX/PHP-FPM
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

# Execute PHP-FPM in foreground as PID 1
echo "Starting PHP-FPM daemon..."
exec php-fpm8.2 -F