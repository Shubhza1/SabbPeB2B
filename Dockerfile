# Stage 1: Build
FROM node:20-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

RUN npm run build


# Stage 2: Serve with NGINX
FROM nginx:alpine

# Copy the NGINX config (create it separately)
RUN mkdir -p /etc/nginx/conf.d

RUN cat > /etc/nginx/conf.d/default.conf << 'NGINX_CONFIG'
server {
    listen 8080 default_server;
    listen [::]:8080 default_server;
    
    root /usr/share/nginx/html;
    index index.html index.htm;
    
    server_name _;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
        access_log off;
    }

    error_page 404 /index.html;
}
NGINX_CONFIG

# Copy built app
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 8080

# Start NGINX in foreground
CMD ["nginx", "-g", "daemon off;"]