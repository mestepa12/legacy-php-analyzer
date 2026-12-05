# syntax=docker/dockerfile:1

# ---- build: install locked production dependencies with the runtime PHP ----
FROM php:8.6-cli-alpine@sha256:19c9ad299d11db9b15a2198c1e5aa8345b1907f0ac48731f50cf024d2b64221e AS build

COPY --from=composer:2@sha256:af98f42dfff7c68ba8d53c2164fd9fde1087b7d449514baa38c418b1f6bc4bac /usr/bin/composer /usr/bin/composer

RUN apk add --no-cache unzip

WORKDIR /app

COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --no-progress --no-ansi --no-autoloader --no-scripts

COPY bin ./bin
COPY src ./src
COPY resources ./resources
RUN composer dump-autoload --no-dev --classmap-authoritative --no-interaction

# ---- runtime: PHP + app only, as non-root ----
FROM php:8.6-cli-alpine@sha256:19c9ad299d11db9b15a2198c1e5aa8345b1907f0ac48731f50cf024d2b64221e

RUN apk upgrade --no-cache \
 && addgroup -S app && adduser -S -G app app

COPY --from=build /app /app

USER app

# Mount the project to analyze here: docker run --rm -v "$PWD:/project:ro" <image> /project
WORKDIR /project

ENTRYPOINT ["php", "/app/bin/analyze"]
