#!/bin/bash
set -euo pipefail

KEA1_IP=""
KEA2_IP=""
HA_IP1="192.168.10.2"
HA_IP2="192.168.10.3"
SSH_USER="usuario"
SSH_PASS=""
ROOT_PASS=""

usage() {
    cat <<EOF
Uso: $(basename "$0") [opciones]

Comprueba el estado de los servicios KEA, Keepalived, reglas iptables y API HA
en los servidores KEA1 y KEA2 segun instrucciones.txt.

Opciones:
  --kea1 IP           IP del servidor KEA1
  --kea2 IP           IP del servidor KEA2
  --ha-ip1 IP         IP interna HA de KEA1 para nmap/curl (por defecto: 192.168.10.2)
  --ha-ip2 IP         IP interna HA de KEA2 para nmap (por defecto: 192.168.10.3)
  --user USUARIO      Usuario SSH (por defecto: usuario)
  --ssh-pass PASS     Contrasena SSH (si se omite, se pedira de forma segura)
  --root-pass PASS    Contrasena de root para su (si se omite, se pedira de forma segura)
  -h, --help          Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --kea1) KEA1_IP="${2:-}"; shift 2 ;;
        --kea2) KEA2_IP="${2:-}"; shift 2 ;;
        --ha-ip1) HA_IP1="${2:-}"; shift 2 ;;
        --ha-ip2) HA_IP2="${2:-}"; shift 2 ;;
        --user) SSH_USER="${2:-}"; shift 2 ;;
        --ssh-pass) SSH_PASS="${2:-}"; shift 2 ;;
        --root-pass) ROOT_PASS="${2:-}"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: Opcion desconocida '$1'" >&2; usage; exit 1 ;;
    esac
done

for cmd in sshpass ssh; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: El comando '$cmd' no esta instalado." >&2
        exit 1
    fi
done

if [[ -z "$KEA1_IP" ]]; then
    read -rp "Introduce la IP del servidor KEA1: " KEA1_IP
fi
if [[ -z "$KEA2_IP" ]]; then
    read -rp "Introduce la IP del servidor KEA2: " KEA2_IP
fi
if [[ -z "$SSH_USER" ]]; then
    read -rp "Introduce el usuario SSH [usuario]: " input_user
    SSH_USER="${input_user:-usuario}"
fi
if [[ -z "$SSH_PASS" ]]; then
    read -rsp "Introduce la contrasena SSH para '$SSH_USER': " SSH_PASS
    echo
fi
if [[ -z "$ROOT_PASS" ]]; then
    read -rsp "Introduce la contrasena de root (para su): " ROOT_PASS
    echo
fi

if [[ -z "$KEA1_IP" || -z "$KEA2_IP" ]]; then
    echo "Error: Debes especificar las IPs de KEA1 y KEA2." >&2
    exit 1
fi

run_remote_root() {
    local ip="$1"
    local remote_cmd="$2"
    SSHPASS="$SSH_PASS" sshpass -e ssh -tt -o StrictHostKeyChecking=accept-new \
        "${SSH_USER}@${ip}" \
        "printf '%s\n' $(printf '%q' "$ROOT_PASS") | su - root -c $(printf '%q' "$remote_cmd")"
}

check_server() {
    local name="$1"
    local ip="$2"
    echo "========================================"
    echo "Comprobando $name ($ip)"
    echo "========================================"

    run_remote_root "$ip" "
        echo '--- Estado kea-dhcp4-server.service ---' &&
        systemctl status kea-dhcp4-server.service --no-pager || true;
        echo '--- Estado keepalived.service ---' &&
        systemctl status keepalived.service --no-pager || true;
        echo '--- Reglas iptables NAT (enmascaramiento) ---' &&
        iptables -L -n -t nat;
        echo '--- Reglas iptables FILTER ---' &&
        iptables -L -n
    "
}

check_server "KEA1" "$KEA1_IP"
check_server "KEA2" "$KEA2_IP"

echo "========================================"
echo "Comprobando puertos HA y API desde KEA1 ($KEA1_IP)"
echo "========================================"
run_remote_root "$KEA1_IP" "
    echo '--- Comprobando puertos 8000 y 8001 en $HA_IP1 y $HA_IP2 ---' &&
    nmap -p 8000,8001 $HA_IP1 $HA_IP2 || true;
    echo '--- Consultando API sin certificado en http://$HA_IP1:8001/ ---' &&
    curl -m 3 -X POST -H 'Content-Type: application/json' -d '{\"command\":\"version-get\"}' http://$HA_IP1:8001/ || true
"

echo "=== Comprobacion finalizada ==="
