#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

KEA1_IP=""
KEA2_IP=""
SSH_USER="usuario"
SSH_PASS=""

usage() {
    cat <<EOF
Uso: $(basename "$0") [opciones]

Realiza una copia de seguridad de los archivos de configuracion de KEA1 y KEA2
y los comprime en archivos .tar.gz dentro de backups/kea1 y backups/kea2.

Opciones:
  --kea1 IP          IP del servidor KEA1 origen
  --kea2 IP          IP del servidor KEA2 origen
  --user USUARIO     Usuario SSH (por defecto: usuario)
  --ssh-pass PASS    Contrasena SSH (si se omite, se pedira de forma segura)
  -h, --help         Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --kea1) KEA1_IP="${2:-}"; shift 2 ;;
        --kea2) KEA2_IP="${2:-}"; shift 2 ;;
        --user) SSH_USER="${2:-}"; shift 2 ;;
        --ssh-pass) SSH_PASS="${2:-}"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: Opcion desconocida '$1'" >&2; usage; exit 1 ;;
    esac
done

for cmd in sshpass scp tar; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: El comando '$cmd' no esta instalado." >&2
        exit 1
    fi
done

if [[ -z "$KEA1_IP" ]]; then
    read -rp "Introduce la IP del servidor KEA1 origen: " KEA1_IP
fi
if [[ -z "$KEA2_IP" ]]; then
    read -rp "Introduce la IP del servidor KEA2 origen: " KEA2_IP
fi
if [[ -z "$SSH_USER" ]]; then
    read -rp "Introduce el usuario SSH [usuario]: " input_user
    SSH_USER="${input_user:-usuario}"
fi
if [[ -z "$SSH_PASS" ]]; then
    read -rsp "Introduce la contrasena SSH para '$SSH_USER': " SSH_PASS
    echo
fi

if [[ -z "$KEA1_IP" || -z "$KEA2_IP" ]]; then
    echo "Error: Debes especificar las IPs de KEA1 y KEA2." >&2
    exit 1
fi

backup_server() {
    local name="$1"
    local ip="$2"
    local dest_dir="$REPO_ROOT/backups/$name"
    local staging_dir
    staging_dir="$(mktemp -d)"

    echo "=== Realizando copia de $name ($ip) ==="
    mkdir -p "$dest_dir"

    SSHPASS="$SSH_PASS" sshpass -e scp -r -o StrictHostKeyChecking=accept-new \
        "${SSH_USER}@${ip}:/etc/kea/kea-dhcp4.conf" \
        "${SSH_USER}@${ip}:/etc/keepalived/keepalived.conf" \
        "${SSH_USER}@${ip}:/home/${SSH_USER}/abrirtodo.sh" \
        "${SSH_USER}@${ip}:/etc/kea/tls" \
        "$staging_dir/"

    local archive_path="$dest_dir/${name}_backup.tar.gz"
    tar -czf "$archive_path" -C "$staging_dir" .
    rm -rf "$staging_dir"

    echo "Copia guardada en: $archive_path"
}

backup_server "kea1" "$KEA1_IP"
backup_server "kea2" "$KEA2_IP"

echo "=== Copias de seguridad completadas ==="
