#!/usr/bin/env bash
# Proves the AI server cannot reach the internet. Run on the server after every network change.
# Expected result: every line says BLOCKED. Keeps a dated evidence file for your records.
set -u
OUT="egress_evidence_$(date +%Y-%m-%d_%H%M).txt"
TARGETS=("https://huggingface.co" "https://ollama.com" "https://www.google.com" "https://1.1.1.1")
CONTAINER="${1:-private-ai-open-webui-1}"   # docker compose default name; check with: docker ps

{
  echo "Egress test, $(date -Is), host $(hostname)"
  for url in "${TARGETS[@]}"; do
    # 1) from the host itself
    if curl -s -o /dev/null -m 8 "$url"; then echo "HOST       $url  REACHABLE  <-- FIX THE FIREWALL"; else echo "HOST       $url  BLOCKED"; fi
    # 2) from inside the chat container (uses python, which the image contains)
    if docker exec "$CONTAINER" python3 -c "import urllib.request,sys; urllib.request.urlopen('$url', timeout=8)" >/dev/null 2>&1; then
      echo "CONTAINER  $url  REACHABLE  <-- FIX THE DOCKER NETWORK"
    else
      echo "CONTAINER  $url  BLOCKED"
    fi
  done
} | tee "$OUT"

if grep -q REACHABLE "$OUT"; then echo "RESULT: FAIL (see $OUT)"; exit 1; else echo "RESULT: PASS (evidence saved to $OUT)"; fi
