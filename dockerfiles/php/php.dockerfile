FROM php:8.4-fpm-alpine

ARG UID=1000
ARG GID=1000

ENV UID=${UID}
ENV GID=${GID}

# 1. 安装系统依赖与编译库（移除冲突的 php-soap，新增 icu-dev 与 libwebp-dev）
RUN apk add --no-cache \
    bash \
    git \
    curl \
    unzip \
    zip \
    nodejs \
    npm \
    supervisor \
    postgresql-client \
    linux-headers \
    libxml2-dev \
    libzip-dev \
    libpng-dev \
    jpeg-dev \
    libwebp-dev \
    freetype-dev \
    oniguruma-dev \
    curl-dev \
    libpq-dev \
    icu-dev \
    $PHPIZE_DEPS

# 2. 编译安装 PHP 核心扩展（新增 intl 与 opcache）
RUN docker-php-ext-configure gd --enable-gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-configure pcntl --enable-pcntl \
    && docker-php-ext-configure intl \
    && docker-php-ext-install -j$(nproc) \
        pgsql \
        pdo \
        pdo_pgsql \
        mbstring \
        exif \
        zip \
        soap \
        bcmath \
        curl \
        sockets \
        posix \
        pcntl \
        intl \
        opcache \
        gd

# 3. 通过 PECL 安装稳定版 Redis 扩展并清理编译临时依赖以减小镜像体积
RUN pecl install redis \
    && docker-php-ext-enable redis \
    && apk del $PHPIZE_DEPS

# 4. 安装 Composer
COPY --from=composer:latest /usr/bin/composer /usr/local/bin/composer

# 5. 配置非 root 运行用户并修正目录归属权
RUN delgroup dialout || true \
    && addgroup -g ${GID} --system laravel \
    && adduser -G laravel --system -D -s /bin/sh -u ${UID} laravel \
    && mkdir -p /var/www/html \
    && chown -R laravel:laravel /var/www/html

RUN sed -i "s/user = www-data/user = laravel/g" /usr/local/etc/php-fpm.d/www.conf \
    && sed -i "s/group = www-data/group = laravel/g" /usr/local/etc/php-fpm.d/www.conf \
    && echo "php_admin_flag[log_errors] = on" >> /usr/local/etc/php-fpm.d/www.conf

WORKDIR /var/www/html

USER laravel

RUN git config --global --add safe.directory /var/www/html

CMD ["php-fpm", "-y", "/usr/local/etc/php-fpm.conf", "-R"]
