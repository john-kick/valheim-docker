# Valheim Dedicated Server Docker Image

This repository contains a Docker setup for running a **Valheim dedicated server** on Linux. It includes automatic updates, world backups, and flexible configuration via environment variables.

## Features

- Runs Valheim server on **Ubuntu 24.04**
- Uses **SteamCMD** to install and update the server
- Automatic **world backups** at startup and on a configurable interval
- Configurable **server name, world, password, ports, and public visibility**
- Auto-restarts the server if it crashes
- Persists world and server configuration using Docker volumes
- Non-root container user for safer execution

## Getting Started

### Build the Docker Image

```bash
docker build -t valheim-server .
```

### Run with Docker

Example using a bind mount for persistent storage:

```bash
docker run -d \
  --name valheim \
  -p 2456-2458:2456-2458/udp \
  -v /srv/valheim:/home/valheim/.config/unity3d/IronGate/Valheim \
  -e SERVER_NAME="Friends World" \
  -e WORLD_NAME="Adventure1" \
  -e SERVER_PASS="hunter42" \
  -e SERVER_PORT=2456 \
  -e SERVER_PUBLIC=1 \
  -e UPDATE_ON_START=1 \
  -e AUTO_BACKUP=1 \
  -e BACKUP_INTERVAL=3600 \
  valheim-server
```

### Run with Docker Compose

Example `docker-compose.yml`

```yml
services:
  valheim:
    image: andrel0104/valheim-server:latest
    container_name: valheim
    restart: unless-stopped
    ports:
      - "2456-2458:2456-2458/udp"
    volumes:
      - valheim_data:/home/valheim/.config/unity3d/IronGate/Valheim
    environment:
      SERVER_NAME: "Friends World"
      WORLD_NAME: "Adventure1"
      SERVER_PASS: "hunter42"
      SERVER_PORT: 2456
      SERVER_PUBLIC: 1
      UPDATE_ON_START: 1
      AUTO_BACKUP: 1
      BACKUP_INTERVAL: 3600

volumes:
  valheim_data:
```

Start the server:

```bash
docker-compose up -d
```
