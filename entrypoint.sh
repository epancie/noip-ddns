#!/usr/bin/env sh
set -e

: "${INTERVAL_SECONDS:=600}"        # ciclo normal (10 min)
: "${NET_WAIT_MAX_SECONDS:=600}"    # espera máx. al boot (10 min)
: "${NET_WAIT_INTERVAL:=5}"         # cada cuánto reintenta
: "${NET_TEST_URL:=https://api.ipify.org}"  # endpoint simple de prueba
: "${REQUIRED_IFACE:=}"             # ej: ppp0 (opcional)

echo "[entrypoint] Esperando conectividad (máx ${NET_WAIT_MAX_SECONDS}s)..."

elapsed=0
# Si pediste una interfaz específica (ppp0/wwan0), esperala primero
if [ -n "$REQUIRED_IFACE" ]; then
  while ! ip link show "$REQUIRED_IFACE" >/dev/null 2>&1; do
    [ "$elapsed" -ge "$NET_WAIT_MAX_SECONDS" ] && { echo "[entrypoint] Timeout esperando interfaz $REQUIRED_IFACE"; break; }
    sleep "$NET_WAIT_INTERVAL"; elapsed=$((elapsed+NET_WAIT_INTERVAL))
  done
fi

# Esperar salida a Internet (TCP/HTTPS OK)
elapsed=0
until curl -fsS --connect-timeout 3 "$NET_TEST_URL" >/dev/null 2>&1; do
  [ "$elapsed" -ge "$NET_WAIT_MAX_SECONDS" ] && { echo "[entrypoint] Timeout esperando Internet, sigo igual y reintento en el loop."; break; }
  sleep "$NET_WAIT_INTERVAL"; elapsed=$((elapsed+NET_WAIT_INTERVAL))
done

echo "[entrypoint] Iniciando loop de actualización cada ${INTERVAL_SECONDS}s"
while true; do
  /usr/local/bin/noip-update.sh || true
  sleep "$INTERVAL_SECONDS"
done

