#!/bin/sh
set -e

echo "Starting Adminer database manager on 0.0.0.0:8080..."
exec php -S 0.0.0.0:8080 -t /var/www/adminer
