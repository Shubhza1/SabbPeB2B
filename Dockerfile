# Stage 1: Build the static frontend assets
FROM node:20-alpine AS builder  # <--- Stage 1 START

WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build 

# ----------------------------------------------------------------------
# Stage 2: Serve the static files with NGINX
# This MUST be the next logical step after the build is complete.
# ----------------------------------------------------------------------
FROM nginx:alpine # <--- Stage 2 START

RUN apk add --no-cache gettext
COPY default.conf.template /etc/nginx/conf.d/default.conf.template
COPY nginx_start.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/nginx_start.sh
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx_start.sh"]