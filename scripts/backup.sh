#!/usr/bin/env bash
# Nightly backup of the Open WebUI data volume (database, uploads, document index, audit log).
# Stops the chat service first so the SQLite database is not copied half-written, then restarts it.
# Run from the compose/ folder, e.g. by cron at 02:00:   0 2 * * * cd /opt/private-ai-kit/compose && ../scripts/backup.sh
set -euo pipefail
DEST="${BACKUP_DEST:-/mnt/nas/ai-backups}"    # NAS share mounted on the host (copy 2)
KEEP_DAYS="${KEEP_DAYS:-35}"
STAMP="$(date +%Y-%m-%d_%H%M)"
VOLUME="private-ai_open_webui_data"           # check with: docker volume ls
FILE="$DEST/open-webui_$STAMP.tar.gz"

mkdir -p "$DEST"
docker compose stop open-webui
trap 'docker compose start open-webui' EXIT   # always restart, even if the copy fails
docker run --rm -v "$VOLUME":/data:ro -v "$DEST":/backup alpine:3 \
  tar czf "/backup/$(basename "$FILE")" -C /data .
sha256sum "$FILE" > "$FILE.sha256"
echo "$(date -Is) backup $FILE $(du -h "$FILE" | cut -f1)" >> "$DEST/backup.log"

# Remove backups older than KEEP_DAYS from the NAS copy (the NAS should also keep its own snapshots).
find "$DEST" -name 'open-webui_*.tar.gz*' -mtime +"$KEEP_DAYS" -delete
# Copy 3 (offline or EU off-site) is a separate weekly step: encrypt before it leaves, e.g. with restic or age.
