FROM php:8.4-fpm-alpine

# Install system dependencies
RUN apk add --no-cache \
  bash \
  curl \
  git \
  unzip \
  vim \
  icu-dev \
  libzip-dev \
  oniguruma-dev \
  mysql-client \
  freetype-dev \
  libjpeg-turbo-dev \
  libpng-dev \
  $PHPIZE_DEPS

# PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
  && docker-php-ext-install \
  pdo \
  pdo_mysql \
  mbstring \
  zip \
  exif \
  pcntl \
  intl \
  gd

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# PHP config
RUN echo "upload_max_filesize=1000M" > /usr/local/etc/php/conf.d/uploads.ini \
  && echo "post_max_size=1000M" >> /usr/local/etc/php/conf.d/uploads.ini

# App directory
WORKDIR /var/www

# Copy source
COPY . .

# Install PHP dependencies
RUN composer install --no-interaction --prefer-dist --optimize-autoloader

# Permissions
RUN chown -R www-data:www-data storage bootstrap/cache \
  && chmod -R 775 storage bootstrap/cache

EXPOSE 8000

CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
