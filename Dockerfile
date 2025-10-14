# Dockerfile (in the root directory)

# Stage 1: Build the static frontend assets
FROM node:20-alpine AS builder  # <-- Start here

WORKDIR /app

# 1. Install dependencies
COPY package*.json ./
RUN npm install

# 2. Copy source code
COPY . .

# 3. Run the build command to generate static files (CRITICAL STEP)
RUN npm run build 


# ----------------------------------------------------------------------
# Stage 2: Serve the static files with a lightweight web server (NGINX)
# The builder stage is now complete, and the 'dist' folder exists!
# ----------------------------------------------------------------------

FROM nginx:alpine

# 1. Install gettext package for envsubst utility
RUN apk add --no-cache gettext

# 2. Copy the configuration template and startup script
COPY default.conf.template /etc/nginx/conf.d/default.conf.template
COPY nginx_start.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/nginx_start.sh

# 3. Copy the built static assets from the builder stage to NGINX's web root
COPY --from=builder /app/dist /usr/share/nginx/html

# 4. Run the custom startup script
EXPOSE 80
CMD ["nginx_start.sh"]