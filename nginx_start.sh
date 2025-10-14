#!/bin/sh

# Replace the NGINX default port (80) with the PORT env variable provided by Cloud Run (default 8080)
# This is required for Cloud Run to find the listening service.
# The `envsubst` command substitutes environment variables into the config file.
envsubst '$PORT' < /etc/nginx/conf.d/default.conf.template > /etc/nginx/conf.d/default.conf

# Start NGINX
exec nginx -g 'daemon off;'