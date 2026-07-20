# syntax=docker/dockerfile:1.4

FROM node:20-alpine AS build

WORKDIR /app

# Install dependencies first to leverage layer caching
COPY GG-Front/package*.json GG-Front/
RUN --mount=type=ssh \
  cd GG-Front && npm ci

# Build the Angular app
COPY GG-Front GG-Front
RUN --mount=type=ssh \
  cd GG-Front && npm run build -- --configuration production

FROM nginx:1.25-alpine

COPY GG-Infra/nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/GG-Front/dist/GG-Front/browser/ /usr/share/nginx/html/
