#!/bin/bash

set -e

echo "=== Chromium Server Auto Installer (linuxserver/docker-chromium) ==="

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check Docker
if ! command_exists docker ; then
    echo "[INFO] Docker not found. Installing Docker..."
    apt-get update -y
    apt-get install -y docker.io
    systemctl enable docker
    systemctl start docker
    echo "[INFO] Docker installed successfully."
else
    echo "[INFO] Docker already installed."
fi

# Check Docker Compose
if ! command_exists docker-compose ; then
    echo "[INFO] Docker Compose not found. Installing Docker Compose..."
    apt-get update -y
    apt-get install -y docker-compose
    echo "[INFO] Docker Compose installed successfully."
else
    echo "[INFO] Docker Compose already installed."
fi

# Ask for username and password
echo -n "Enter Chromium username: "
read CHROMIUM_USER
echo -n "Enter Chromium password: "
read -s CHROMIUM_PASSWORD
echo

# Create working directory
WORKDIR="/opt/chromium-server"
if [ ! -d "$WORKDIR" ]; then
    echo "[INFO] Creating working directory at $WORKDIR"
    mkdir -p "$WORKDIR"
fi
cd "$WORKDIR"

# Create .env file
echo "[INFO] Creating .env file"
cat > .env <<EOF
CHROMIUM_USER=$CHROMIUM_USER
CHROMIUM_PASSWORD=$CHROMIUM_PASSWORD
EOF

# Create docker-compose.yml
echo "[INFO] Writing docker-compose.yml"
cat > docker-compose.yml <<EOF
version: '3.8'

services:
  chromium:
    image: lscr.io/linuxserver/chromium:latest
    container_name: chromium
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=UTC
      - CUSTOM_USER=\${CHROMIUM_USER}
      - PASSWORD=\${CHROMIUM_PASSWORD}
    volumes:
      - ./config:/config
    ports:
      - "3000:3000"
      - "3001:3001"
    shm_size: "1gb"
    restart: unless-stopped
EOF

# Create config directory if not exists
if [ ! -d "./config" ]; then
    echo "[INFO] Creating config directory"
    mkdir -p "./config"
    chown -R 1000:1000 ./config
fi

# Start container
echo "[INFO] Starting Chromium container..."
docker-compose up -d

echo "[SUCCESS] Chromium server is running."
echo "         URL (HTTP):  http://<YOUR_SERVER_IP>:3000"
echo "         URL (HTTPS): https://<YOUR_SERVER_IP>:3001"
echo "         Username: $CHROMIUM_USER"
echo "         Password: (hidden, saved in $WORKDIR/.env)"
