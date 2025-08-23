# noip-ddns

## 1. construir el container 

1. Crear el archivo con variables de entorno, por ejmeplo:

`tee .env > /dev/null  <<'EOF'
#variales de entorno con datos de user/pass/entrada ddns
NOIP_USER=3xgvmyt
NOIP_PASS=SorUv85KxFiu
NOIP_HOSTS=rmentorpi.ddns.net
UPDATE_IPV6=false
NET_WAIT_MAX_SECONDS=600 # espera máx. al boot (10 min)
NET_WAIT_INTERVAL=5  # cada cuánto reintenta
NET_TEST_URL='https://api.ipify.org' # endpoint simple de prueba
INTERVAL_SECONDS=120  # ciclo normal (2 min, deberia ser 10min)
EOF
`
y luego construir el container

`docker compose build`

## 2. Agregara systemd para que se inicia desde el booteo del dispsitivo

1. Editar  noip-ddns.service  y moficar el WorkingDirectory a donde se encuentre `docker-compose.yml` por ejemplo:

`WorkingDirectory=/home/pi/noip-ddns`

2. Copiar noip-ddns.service a /etc/systemd/system

`sudo cp noip-ddns.service /etc/systemd/system/`

3. Activar el servicio 

`sudo systemctl daemon-reload`
`sudo systemctl enable --now noip-ddns.service`

## 3. Comprobar el servicio

`docker compose logs -f`

Deberia verse algo como lo siguiente:

`noip-ddns  | [entrypoint] Iniciando loop de actualización cada 600s
noip-ddns  | [2025-08-15 15:43:54] [rmentorpi.ddns.net][ipv4] Sin cambios (nochg) -> 181.229.214.221
noip-ddns  | [entrypoint] Iniciando loop de actualización cada 600s
noip-ddns  | [2025-08-15 15:46:42] [rmentorpi.ddns.net][ipv4] Sin cambios (nochg) -> 181.229.214.221
noip-ddns  | [entrypoint] Iniciando loop de actualización cada 600s
noip-ddns  | [2025-08-15 15:43:54] [rmentorpi.ddns.net][ipv4] Sin cambios (nochg) -> 181.229.214.221
noip-ddns  | [entrypoint] Iniciando loop de actualización cada 600s
noip-ddns  | [2025-08-15 15:46:42] [rmentorpi.ddns.net][ipv4] Sin cambios (nochg) -> 181.229.214.221
`


