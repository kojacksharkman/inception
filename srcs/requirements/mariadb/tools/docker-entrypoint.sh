#!/bin/bash
set -e

# Read sensitive passwords from Docker Secrets files
DB_PASSWORD=$(cat /run/secrets/db_password | tr -d '\r\n')
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password | tr -d '\r\n')

# Ensure mysql directory exists and has correct ownership
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Initialize database directory if it hasn't been initialized yet
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    if [ ! -d "/var/lib/mysql/mysql" ]; then
        echo "Initializing MariaDB system tables..."
        mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null
    fi

    echo "Configuring database users and permissions..."
    # Start temporary daemon to bootstrap database configuration
    mariadbd --user=mysql --skip-networking &
    pid="$!"

    # Wait for temporary daemon to start
    until mariadb-admin ping --silent; do
        sleep 1
    done

    # Run SQL setup commands
    mariadb -u root <<EOF
-- Set root password
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';

-- Create database
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;

-- Create WordPress user with remote host privileges
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

-- Apply changes
FLUSH PRIVILEGES;
EOF

    echo "Shutting down temporary MariaDB bootstrap process..."
    if ! mariadb-admin shutdown -u root -p"${DB_ROOT_PASSWORD}"; then
        kill -s TERM "$pid"
    fi
    wait "$pid" 2>/dev/null || true
    echo "MariaDB initial database setup complete."
fi

# Execute main MariaDB process in foreground as PID 1
echo "Starting MariaDB daemon..."
exec mariadbd --user=mysql