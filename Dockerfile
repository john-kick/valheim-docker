FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install required dependencies
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        lib32gcc-s1 lib32stdc++6 zlib1g:i386 \
        libstdc++6 libcurl4 libgl1 libglx-mesa0 libgl1-mesa-dri \
        libpulse0 \
        ca-certificates wget curl tar xz-utils && \
    rm -rf /var/lib/apt/lists/*

# Create user
RUN useradd -m -d /home/valheim valheim

# Environment variables
ENV STEAMCMD_DIR=/home/valheim/steamcmd \
    VALHEIM_DIR=/home/valheim/valheim \
    VALHEIM_DATA=/home/valheim/.config/unity3d/IronGate/Valheim \
    SERVER_NAME="My Valheim Server" \
    WORLD_NAME="Dedicated" \
    SERVER_PASS="secret" \
    SERVER_PORT=2456 \
    SERVER_PUBLIC=1 \
    UPDATE_ON_START=1 \
    AUTO_BACKUP=1 \
    BACKUP_INTERVAL=3600

# Install SteamCMD as root
RUN mkdir -p $STEAMCMD_DIR $VALHEIM_DIR $VALHEIM_DATA && \
    cd $STEAMCMD_DIR && \
    wget https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz && \
    tar -xvzf steamcmd_linux.tar.gz && \
    rm steamcmd_linux.tar.gz && \
    chmod +x steamcmd.sh && \
    chown -R valheim:valheim /home/valheim

# Copy start script
COPY start.sh /start.sh
RUN chmod +x /start.sh && chown valheim:valheim /start.sh

# Switch to valheim user
USER valheim

# Expose ports
EXPOSE 2456-2458/udp

# Persist config/worlds
VOLUME ["/home/valheim/.config/unity3d/IronGate/Valheim"]

# Entrypoint
ENTRYPOINT ["/start.sh"]
