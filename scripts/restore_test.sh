#!/usr/bin/env bash
# Quarterly restore test, on a SPARE machine with this kit installed (never on the live server).
# Usage: ../scripts/restore_test.sh /path/to/open-webui_YYYY-MM-DD_HHMM.tar.gz
set -euo pipefail
FILE="${1:?backup file}"
VOLUME="private-ai_open_webui_data"
sha256sum -c "$FILE.sha256"
docker compose down
docker volume rm "$VOLUME" 2>/dev/null || true
docker volume create "$VOLUME"
docker run --rm -v "$VOLUME":/data -v "$(dirname "$FILE")":/backup:ro alpine:3 \
  tar xzf "/backup/$(basename "$FILE")" -C /data
docker compose up -d
echo "Restored $FILE on $(date -I). Now check by hand: a test user can log in, sees their groups,"
echo "and a document search returns an answer with its source. Record the result in your test log."
