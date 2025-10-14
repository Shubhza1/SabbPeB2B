FROM node:20-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build 

FROM nginx:alpine

RUN apk add --no-cache gettext
COPY default.conf.template /etc/nginx/conf.d/default.conf.template
COPY nginx_start.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/nginx_start.sh
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 8080
CMD ["nginx_start.sh"]