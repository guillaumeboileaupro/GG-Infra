# syntax=docker/dockerfile:1.4

FROM node:20-alpine AS build

WORKDIR /app

COPY personal-cloud-front/package*.json personal-cloud-front/
RUN cd personal-cloud-front && npm ci

COPY personal-cloud-front personal-cloud-front
RUN cd personal-cloud-front && npm run build -- --configuration production

FROM nginx:1.25-alpine

COPY personal-cloud-infra/nginx/pwa-local.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/personal-cloud-front/dist/personal-cloud-front/browser/ /usr/share/nginx/html/
