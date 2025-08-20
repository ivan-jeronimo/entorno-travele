FROM php:7.4-apache

# Get the host user's UID and GID (replace with your actual IDs)
ARG UID=1000
ARG GID=1000

# Install dependencies and extensions
RUN apt-get update && apt-get install -y \
    vsftpd \
    git \
    libzip-dev \
    libjpeg-dev \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libfreetype6-dev \
    default-mysql-client \
    --no-install-recommends && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-install -j$(nproc) gd pdo_mysql opcache mbstring zip exif

# Enable Apache rewrite module
RUN a2enmod rewrite

# Create the ftpuser with the same UID/GID as the host user
RUN groupadd -g ${GID} ftpuser && useradd -m -s /bin/bash -u ${UID} -g ${GID} ftpuser

# Copy Apache configuration
COPY 000-default.conf /etc/apache2/sites-available/000-default.conf
RUN a2dissite 000-default.conf && a2ensite 000-default.conf

# Configure vsftpd
COPY vsftpd.conf /etc/vsftpd.conf

# Expose ports for web (80) and FTP (21)
EXPOSE 80 21

# Set the working directory
WORKDIR /www

# Set up the entrypoint script
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

CMD ["/usr/local/bin/entrypoint.sh"]