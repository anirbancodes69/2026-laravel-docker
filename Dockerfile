FROM php:8.3-fpm-alpine

# System deps
RUN apk add --no-cache \
    bash git curl zip unzip \
    libpng-dev libjpeg-turbo-dev libwebp-dev \
    libzip-dev oniguruma-dev icu-dev zlib-dev \
    linux-headers autoconf make g++

# PHP extensions
RUN docker-php-ext-configure gd --with-jpeg --with-webp \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd intl zip

# Redis extension
RUN pecl install redis \
    && docker-php-ext-enable redis

# Install Composer (from official image)
COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

CMD ["php-fpm"]
