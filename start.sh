#!/bin/bash
set -euo pipefail

# Ensure LD_LIBRARY_PATH is set
export LD_LIBRARY_PATH="$STEAMCMD_DIR/linux64:${LD_LIBRARY_PATH:-}"

VALHEIM_CONFIG="${VALHEIM_DATA}"
WORLD_DIR="$VALHEIM_CONFIG/worlds_local"
BACKUP_DIR="$VALHEIM_CONFIG/backups"

mkdir -p "$WORLD_DIR" "$BACKUP_DIR"
touch "$VALHEIM_CONFIG/adminlist.txt" \
      "$VALHEIM_CONFIG/banlist.txt" \
      "$VALHEIM_CONFIG/permittedlist.txt"

# Update Valheim server if enabled
if [ "${UPDATE_ON_START:-1}" -eq 1 ]; then
    echo "Updating Valheim server..."
    cd "$STEAMCMD_DIR"
    ./steamcmd.sh +force_install_dir "$VALHEIM_DIR" +login anonymous +app_update 896660 validate +quit
    chown -R valheim:valheim "$VALHEIM_DIR"
fi

# Backup function
backup_worlds() {
    if [ -d "$WORLD_DIR" ] && [ "$(ls -A "$WORLD_DIR")" ]; then
        TS=$(date +"%Y%m%d_%H%M%S")
        DEST="$BACKUP_DIR/worlds_$TS"
        mkdir -p "$DEST"
        cp -r "$WORLD_DIR"/* "$DEST"/
        chown -R valheim:valheim "$DEST"
        echo "Backup created at $DEST"
    fi
}

# Initial backup at startup if enabled
if [ "${AUTO_BACKUP:-1}" -eq 1 ]; then
    backup_worlds
fi

# Start periodic backup loop in background
if [ "${AUTO_BACKUP:-1}" -eq 1 ]; then
    BACKUP_INTERVAL="${BACKUP_INTERVAL:-3600}"
    (
        while true; do
            sleep "$BACKUP_INTERVAL"
            backup_worlds
        done
    ) &
fi

# Verify server binary exists
if [ ! -f "$VALHEIM_DIR/valheim_server.x86_64" ]; then
    echo "Error: valheim_server.x86_64 not found!"
    exit 1
fi

# Launch server with auto-restart
cd "$VALHEIM_DIR"
while true; do
    echo "Starting Valheim server: ${SERVER_NAME:-My Valheim Server} on port ${SERVER_PORT:-2456}"
    ./valheim_server.x86_64 \
        -name "${SERVER_NAME:-My Valheim Server}" \
        -port "${SERVER_PORT:-2456}" \
        -world "${WORLD_NAME:-Dedicated}" \
        -password "${SERVER_PASS:-secret}" \
        -public "${SERVER_PUBLIC:-1}" \
        -savedir "$VALHEIM_CONFIG" \
        | tee /home/valheim/valheim_server.log

    echo "Server stopped or crashed. Restarting in 10s..."
    sleep 10
done
