#!/usr/bin/env bash
set -euo pipefail

# Config vía variables de entorno
: "${NOIP_USER:?Falta NOIP_USER}"
: "${NOIP_PASS:?Falta NOIP_PASS}"
: "${NOIP_HOSTS:?Falta NOIP_HOSTS}"     # coma separada: host1,host2
: "${UPDATE_IPV6:=false}"

UA="noip-curl/1.0 (container)"
STATE_DIR="/state"
LOG_TAG="noip-update"

mkdir -p "$STATE_DIR"

log() { echo "[$(date '+%F %T')] $*"; }

get_ip4() { curl -fsS4 https://api.ipify.org || true; }
get_ip6() { curl -fsS6 https://api64.ipify.org || true; }

update_host() {
  local host="$1" proto="$2" cached_file="" ip="" myip_param="" resp=""
  if [[ "$proto" == "ipv4" ]]; then
    cached_file="$STATE_DIR/last_ipv4"
    ip="$(get_ip4)"
  else
    cached_file="$STATE_DIR/last_ipv6"
    ip="$(get_ip6)"
  fi

  # Si detectamos IP y no cambió, evitamos update.
  if [[ -n "$ip" ]] && [[ -f "$cached_file" ]] && [[ "$(cat "$cached_file")" == "$ip" ]]; then
    log "[$host][$proto] IP sin cambios ($ip), no se actualiza."
    return 0
  fi

  [[ -n "$ip" ]] && myip_param="&myip=$ip"

  resp="$(curl -fsS -u "${NOIP_USER}:${NOIP_PASS}" \
      -A "$UA" "https://dynupdate.no-ip.com/nic/update?hostname=${host}${myip_param}" || true)"

  case "$resp" in
    good\ * )
      new_ip="${resp#good }"; echo "$new_ip" > "$cached_file"
      log "[$host][$proto] Actualizado OK -> $new_ip"
      ;;
    nochg\ * )
      cur_ip="${resp#nochg }"; echo "$cur_ip" > "$cached_file"
      log "[$host][$proto] Sin cambios (nochg) -> $cur_ip"
      ;;
    badauth* ) log "[$host][$proto] ERROR: badauth (usuario/clave)"; return 1 ;;
    nohost* )  log "[$host][$proto] ERROR: nohost (host no existe en tu cuenta)"; return 1 ;;
    badagent* )log "[$host][$proto] ERROR: badagent"; return 1 ;;
    "!donator"* )log "[$host][$proto] ERROR: !donator"; return 1 ;;
    abuse* )   log "[$host][$proto] ERROR: abuse"; return 1 ;;
    911* )     log "[$host][$proto] ERROR: 911 (temporal)."; return 75 ;;
    * )        log "[$host][$proto] RESPUESTA: $resp" ;;
  esac
}

main() {
  IFS=',' read -r -a HOSTS <<< "$NOIP_HOSTS"
  exit_code=0
  for h in "${HOSTS[@]}"; do
    update_host "$h" "ipv4" || exit_code=$?
    [[ "${UPDATE_IPV6,,}" == "true" ]] && update_host "$h" "ipv6" || true
  done
  return "$exit_code"
}

main


