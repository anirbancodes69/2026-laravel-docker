🚀 Laravel 12 + Nginx + MySQL + Redis – Docker Setup (Mac-ready)
This guide documents the exact steps, commands, and file structures you need to recreate the setup anytime in the future.


✅ 1. Project Structure
laravel12-docker/
 ├── docker-compose.yml
 ├── Dockerfile
 ├── docker/
 │   └── nginx/
 │       └── default.conf
 └── src/               # Laravel code will live here


✅ 2. Create Project Folder
mkdir laravel12-docker
cd laravel12-docker
mkdir -p docker/nginx src


✅ 3. Create docker-compose.yml
version: "3.9"

services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: laravel12-app
    restart: unless-stopped
    working_dir: /var/www/html
    volumes:
      - ./src:/var/www/html
    depends_on:
      - mysql
      - redis

  nginx:
    image: nginx:1.27-alpine
    container_name: laravel12-nginx
    restart: unless-stopped
    ports:
      - "8000:80"
    volumes:
      - ./src:/var/www/html             # IMPORTANT FIX
      - ./docker/nginx/default.conf:/etc/nginx/conf.d/default.conf
    depends_on:
      - app

  mysql:
    image: mysql:8.4
    container_name: laravel12-mysql
    restart: unless-stopped
    environment:
      MYSQL_DATABASE: laravel
      MYSQL_ROOT_PASSWORD: root
      MYSQL_USER: laravel
      MYSQL_PASSWORD: secret
    ports:
      - "3306:3306"
    volumes:
      - dbdata:/var/lib/mysql

  redis:
    image: redis:7-alpine
    container_name: laravel12-redis
    restart: unless-stopped
    ports:
      - "6379:6379"
    volumes:
      - redisdata:/data

volumes:
  dbdata:
  redisdata:


✅ 4. Create Dockerfile
FROM php:8.3-fpm-alpine

RUN apk add --no-cache \
    bash git curl zip unzip \
    libpng-dev libjpeg-turbo-dev libwebp-dev \
    libzip-dev icu-dev zlib-dev oniguruma-dev \
    linux-headers autoconf make g++

RUN docker-php-ext-configure gd --with-jpeg --with-webp \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd intl zip

RUN pecl install redis \
    && docker-php-ext-enable redis

COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

CMD ["php-fpm"]


✅ 5. Nginx Config (docker/nginx/default.conf)
server {
    listen 80;
    server_name localhost;
    root /var/www/html/public;
    index index.php index.html;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        include fastcgi_params;
        fastcgi_pass app:9000;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        fastcgi_param PATH_INFO $fastcgi_path_info;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }
}


✅ 6. Build & Start the Containers
docker compose up -d --build
Check running containers:
docker compose ps


✅ 7. Install Laravel Inside the Container
Enter the PHP-FPM container:
docker compose exec app bash
Create new Laravel app inside the src folder:
composer create-project laravel/laravel . "12.*"
Set permissions:
chown -R www-data:www-data storage bootstrap/cache
Exit:
exit


✅ 8. Configure .env
Edit src/.env:
APP_URL=http://localhost:8000

DB_CONNECTION=mysql
DB_HOST=mysql
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=laravel
DB_PASSWORD=secret

CACHE_DRIVER=redis
SESSION_DRIVER=redis
QUEUE_CONNECTION=redis

REDIS_HOST=redis
REDIS_PORT=6379


✅ 9. Run Laravel Commands
docker compose exec app bash
php artisan key:generate
php artisan migrate
exit


✅ 10. Access the App
Open:
👉 http://localhost:8000
📌 Useful Commands (Quick Reference)
Restart containers
docker compose restart
Stop containers
docker compose down
Stop + remove volumes (fresh DB)
docker compose down -v
View logs
docker compose logs -f
Enter app container
docker compose exec app bash


🎉 DONE — Laravel 12 + MySQL + Redis + Nginx on Docker
This documentation is production-grade and reusable for all future projects.