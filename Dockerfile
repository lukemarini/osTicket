FROM php:8.2-apache

RUN apt-get update && apt-get install -y \
    libzip-dev unzip zip \
    libpng-dev libjpeg-dev libfreetype6-dev \
    libicu-dev \
    default-mysql-client \
    curl \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install mysqli pdo pdo_mysql gd intl zip opcache \
    && a2enmod rewrite \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html

RUN curl -L -o osticket.zip https://github.com/osTicket/osTicket/releases/download/v1.18.3/osTicket-v1.18.3.zip \
    && unzip osticket.zip -d /tmp/osticket \
    && cp -r /tmp/osticket/upload/* /var/www/html/ \
    && rm -rf osticket.zip /tmp/osticket

RUN cp /var/www/html/include/ost-sampleconfig.php /var/www/html/include/ost-config.php \
    && chmod 0666 /var/www/html/include/ost-config.php \
    && chown -R www-data:www-data /var/www/html

EXPOSE 80
