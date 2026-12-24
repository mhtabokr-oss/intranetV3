FROM php:8.3-fpm-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends git unzip make g++ python3 \
    libicu-dev libpng-dev libjpeg62-turbo-dev libfreetype-dev libxml2-dev libzip-dev libonig-dev libldap2-dev
RUN docker-php-ext-configure gd --with-jpeg --with-freetype \
 && docker-php-ext-configure ldap --with-libdir=lib/$(gcc -dumpmachine) \
 && docker-php-ext-install pdo_mysql gd intl zip calendar bcmath opcache ldap
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
# Node est nécessaire dans la même image : le build JS appelle aussi PHP
COPY --from=node:20-bookworm-slim /usr/local/bin/node /usr/local/bin/node
COPY --from=node:20-bookworm-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && npm install -g yarn
RUN echo "memory_limit=-1" > /usr/local/etc/php/conf.d/demo.ini
WORKDIR /var/www/project
