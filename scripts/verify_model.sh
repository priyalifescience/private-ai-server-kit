#!/usr/bin/env bash
# Record and check SHA-256 hashes of model files, so you know exactly which model you validated.
#
#   On the admin PC, after downloading:   ./verify_model.sh record /path/to/model-folder
#     -> writes model-folder.sha256 ; compare each hash with the one shown on the model's
#        Hugging Face "Files" page (each large file lists its SHA256), then copy folder + .sha256 in.
#   On the AI server, after copying:      ./verify_model.sh check /path/to/model-folder
#     -> fails if any file differs from what was recorded.
set -euo pipefail
mode="${1:?record|check}"; dir="${2:?model folder}"; list="${dir%/}.sha256"

case "$mode" in
  record)
    (cd "$dir" && find . -type f ! -name '*.sha256' -print0 | sort -z | xargs -0 sha256sum) > "$list"
    echo "Recorded $(wc -l < "$list") files in $list on $(date -I). Compare large files with the hashes on the model page."
    ;;
  check)
    (cd "$dir" && sha256sum --quiet -c "$list") && echo "OK: all files match $list" ;;
  *) echo "usage: $0 record|check <folder>"; exit 2 ;;
esac
