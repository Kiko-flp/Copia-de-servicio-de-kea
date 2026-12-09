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
- `instrucciones.txt`: Notas originales de instalación, comprobación y rutas de archivos.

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
