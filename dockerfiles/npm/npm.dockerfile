FROM node:current-alpine

RUN apk add --no-cache php84 php84-cli php84-pdo php84-mbstring php84-xml php84-tokenizer php84-dom php84-ctype php84-fileinfo php84-curl php84-pgsql php84-zip php84-bcmath php84-intl php84-gd php84-openssl php84-phar php84-session \
    && ln -sf /usr/bin/php84 /usr/local/bin/php \
    && php -v \
    && node -v
	
WORKDIR /var/www/html

ENTRYPOINT ["npm"]