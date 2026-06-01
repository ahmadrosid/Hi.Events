#!/bin/bash
set -euo pipefail

WORKSPACE_ROOT="/home/user/workspace"

echo "Setting up Backend..."
cd "$WORKSPACE_ROOT/backend"

if [ ! -f .env ]; then
    cp .env.example .env
fi

# Configure backend environment variables for local sandbox development
sed -i 's/^DB_CONNECTION=.*/DB_CONNECTION=pgsql/' .env
sed -i 's/^DB_HOST=.*/DB_HOST=127.0.0.1/' .env
sed -i 's/^DB_PORT=.*/DB_PORT=5432/' .env
sed -i 's/^DB_DATABASE=.*/DB_DATABASE=backend/' .env
sed -i 's/^DB_USERNAME=.*/DB_USERNAME=username/' .env
sed -i 's/^DB_PASSWORD=.*/DB_PASSWORD=password/' .env
sed -i 's/^MAIL_MAILER=.*/MAIL_MAILER=log/' .env
sed -i 's|^APP_URL=.*|APP_URL=http://127.0.0.1|' .env
sed -i 's/^APP_PORT=.*/APP_PORT=8000/' .env
sed -i 's|^APP_FRONTEND_URL=.*|APP_FRONTEND_URL=http://127.0.0.1:5678|' .env
sed -i 's/^FILESYSTEM_PUBLIC_DISK=.*/FILESYSTEM_PUBLIC_DISK=public/' .env
sed -i 's/^FILESYSTEM_PRIVATE_DISK=.*/FILESYSTEM_PRIVATE_DISK=local/' .env
sed -i 's|^APP_CDN_URL=.*|APP_CDN_URL=http://127.0.0.1:8000/storage|' .env

echo "Installing backend composer packages..."
composer install --no-interaction --prefer-dist

echo "Generating backend application key..."
php artisan key:generate --force

echo "Running migrations..."
php artisan migrate --force

echo "Creating storage symbolic link..."
php artisan storage:link --force

echo "Setting up Frontend..."
cd "$WORKSPACE_ROOT/frontend"

if [ ! -f .env ]; then
    cp .env.example .env
fi

# Configure frontend environment variables for local sandbox development
sed -i 's|^VITE_API_URL_CLIENT=.*|VITE_API_URL_CLIENT=http://127.0.0.1:8000|' .env
sed -i 's|^VITE_API_URL_SERVER=.*|VITE_API_URL_SERVER=http://127.0.0.1:8000|' .env
sed -i 's|^VITE_FRONTEND_URL=.*|VITE_FRONTEND_URL=http://127.0.0.1:5678|' .env

echo "Installing frontend packages..."
yarn install

echo "Extracting and compiling messages for localization..."
yarn messages:extract
yarn messages:compile

echo "Local setup finished successfully!"
