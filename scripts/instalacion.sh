#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

KEA1_IP=""
KEA2_IP=""
SSH_USER="usuario"
SSH_PASS=""
ROOT_PASS=""

PACKAGES="keepalived conntrackd conntrack nftables kea-dhcp4-server chrony socat jq tcpdump kea-ctrl-agent"

usage() {
    cat <<EOF
Uso: $(basename "$0") [opciones]

Instala los paquetes necesarios y restaura la configuracion de KEA1 y KEA2
en los servidores destino a partir de las copias comprimidas.

Opciones:
  --kea1 IP           IP del nuevo servidor KEA1
  --kea2 IP           IP del nuevo servidor KEA2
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
        --user) SSH_USER="${2:-}"; shift 2 ;;
        --ssh-pass) SSH_PASS="${2:-}"; shift 2 ;;
        --root-pass) ROOT_PASS="${2:-}"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: Opcion desconocida '$1'" >&2; usage; exit 1 ;;
    esac
done

for cmd in sshpass ssh scp tar; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: El comando '$cmd' no esta instalado." >&2
        exit 1
    fi
done

if [[ -z "$KEA1_IP" ]]; then
    read -rp "Introduce la IP del nuevo servidor KEA1: " KEA1_IP
fi
if [[ -z "$KEA2_IP" ]]; then
    read -rp "Introduce la IP del nuevo servidor KEA2: " KEA2_IP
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

restore_server() {
    local name="$1"
    local ip="$2"
    local archive_path="$REPO_ROOT/backups/$name/${name}_backup.tar.gz"

    if [[ ! -f "$archive_path" ]]; then
        echo "Error: No se encuentra el archivo de copia '$archive_path'. Ejecuta primero copiaskeas.sh." >&2
        exit 1
    fi

    echo "=== Instalando paquetes en $name ($ip) ==="
    run_remote_root "$ip" "apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y $PACKAGES"

    echo "=== Descomprimiendo y subiendo configuracion a $name ($ip) ==="
    local staging_dir
    staging_dir="$(mktemp -d)"
    tar -xzf "$archive_path" -C "$staging_dir"

    SSHPASS="$SSH_PASS" sshpass -e ssh -o StrictHostKeyChecking=accept-new \
        "${SSH_USER}@${ip}" "rm -rf /tmp/kea_restore && mkdir -p /tmp/kea_restore"

    SSHPASS="$SSH_PASS" sshpass -e scp -r -o StrictHostKeyChecking=accept-new \
        "$staging_dir/"* "${SSH_USER}@${ip}:/tmp/kea_restore/"

    rm -rf "$staging_dir"

    echo "=== Aplicando archivos y reiniciando servicios en $name ($ip) ==="
    local apply_cmd="
        mkdir -p /etc/kea /etc/keepalived &&
        cp -f /tmp/kea_restore/kea-dhcp4.conf /etc/kea/kea-dhcp4.conf &&
        cp -f /tmp/kea_restore/keepalived.conf /etc/keepalived/keepalived.conf &&
        rm -rf /etc/kea/tls &&
        cp -r /tmp/kea_restore/tls /etc/kea/tls &&
        cp -f /tmp/kea_restore/abrirtodo.sh /home/${SSH_USER}/abrirtodo.sh &&
        chmod +x /home/${SSH_USER}/abrirtodo.sh &&
        chown ${SSH_USER}:${SSH_USER} /home/${SSH_USER}/abrirtodo.sh &&
        rm -rf /tmp/kea_restore &&
        bash /home/${SSH_USER}/abrirtodo.sh &&
        systemctl enable --now kea-dhcp4-server.service kea-ctrl-agent.service keepalived.service &&
        systemctl restart kea-dhcp4-server.service kea-ctrl-agent.service keepalived.service
    "
    run_remote_root "$ip" "$apply_cmd"

    echo "=== $name ($ip) configurado correctamente ==="
}

restore_server "kea1" "$KEA1_IP"
restore_server "kea2" "$KEA2_IP"

echo "=== Instalacion y restauracion completadas. Puedes verificar los servicios con ./scripts/comprobacion.sh ==="
