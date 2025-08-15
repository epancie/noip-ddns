#!/usr/bin/env sh
set -e

# intervalo en segundos (default 600 = 10 min)
: "${INTERVAL_SECONDS:=600}"

echo "[entrypoint] Iniciando loop de actualización cada ${INTERVAL_SECONDS}s"
while true; do
  /usr/local/bin/noip-update.sh || true
  sleep "$INTERVAL_SECONDS"
done

