#!/bin/sh

# Create the .env file if QDRANT_URL is provided
if [ -n "$BACKEND_URL" ]; then
    mkdir -p /usr/share/nginx/html/assets
    echo "BACKEND_URL=$BACKEND_URL" > /usr/share/nginx/html/assets/.env
fi

# Start Nginx
nginx -g "daemon off;"
