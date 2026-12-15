# Copias y Despliegue de Servidores KEA DHCP HA

Repositorio con los scripts y documentación para realizar copias de seguridad, instalar/restaurar y comprobar dos servidores KEA DHCP en alta disponibilidad (`KEA1` y `KEA2`) con `keepalived`, `kea-ctrl-agent` y reglas `iptables`.

## Estructura del repositorio

- `scripts/` — Scripts de automatización:
  - `scripts/copiaskeas.sh`: Descarga la configuración de KEA1 y KEA2 y la comprime en `backups/kea1/kea1_backup.tar.gz` y `backups/kea2/kea2_backup.tar.gz`.
  - `scripts/instalacion.sh`: Instala los paquetes necesarios en los nuevos servidores, restaura la configuración y reinicia los servicios.
  - `scripts/comprobacion.sh`: Verifica los servicios, las reglas `iptables`, los puertos HA (`8000`/`8001`) y la API.
- `puntos/` — Documentación detallada por cada fase:
  - [`puntos/01-arquitectura-y-requisitos.md`](puntos/01-arquitectura-y-requisitos.md)
  - [`puntos/02-copia-de-seguridad.md`](puntos/02-copia-de-seguridad.md)
  - [`puntos/03-instalacion-y-restauracion.md`](puntos/03-instalacion-y-restauracion.md)
  - [`puntos/04-comprobacion-y-firewall.md`](puntos/04-comprobacion-y-firewall.md)

## Uso rápido

```bash
# 1. Hacer copia de seguridad de los servidores actuales
./scripts/copiaskeas.sh --kea1 172.26.10.168 --kea2 172.26.11.27 --user usuario

# 2. Instalar y restaurar en los nuevos servidores
./scripts/instalacion.sh --kea1 <IP_NUEVO_KEA1> --kea2 <IP_NUEVO_KEA2> --user usuario

# 3. Comprobar servicios y conectividad HA
./scripts/comprobacion.sh --kea1 <IP_KEA1> --kea2 <IP_KEA2> --ha-ip1 192.168.10.2 --ha-ip2 192.168.10.3
```

Si omites los parámetros, los scripts te pedirán las IPs, usuario y contraseñas de forma interactiva. Ejecuta `--help` en cualquier script para ver todas sus opciones.

### Prerrequisitos

- **Sistema operativo:** Debian 12/13 o Ubuntu 22.04/24.04 con acceso `root` / `sudo`.
- **Red / Puertos:** `22/TCP` (SSH), `67/UDP` (DHCP) y `8000-8001/TCP` (`kea-ctrl-agent` HA).
- **Paquetes requeridos:** `kea-dhcp4-server`, `kea-ctrl-agent`, `keepalived`, `iptables`, `nmap`, `curl`.

### Esquema de infraestructura y servicios

**Leyenda:** 🟣 Importante · 🔵 Red interna HA (`192.168.10.0/24`)

```text
Servicio KEA DHCP en Alta Disponibilidad
├── 🟣 KEA1 (172.26.10.168 / 🔵 HA 192.168.10.2)     -> kea-dhcp4-server + keepalived + kea-ctrl-agent
├── 🟣 KEA2 (172.26.11.27  / 🔵 HA 192.168.10.3)     -> kea-dhcp4-server + keepalived + kea-ctrl-agent
└── Scripts de operación                               -> copiaskeas.sh, instalacion.sh y comprobacion.sh
```

### Licencia

Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.
