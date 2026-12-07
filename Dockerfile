FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN sed -i "s|export const API = .*|export const API = '/api'|; s|export const DEMO = .*|export const DEMO = false|" src/api.js
RUN grep -q "export const DEMO = false" src/api.js
RUN npm run build


FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80