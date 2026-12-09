# 3. Instalación y Restauración (`scripts/instalacion.sh`)

El script `scripts/instalacion.sh` prepara dos servidores nuevos (`KEA1` y `KEA2`) dejando el servicio operativo a partir de las copias generadas por `copiaskeas.sh`.

## Fases que ejecuta por cada servidor

1. **Instalación de paquetes**: Ejecuta `apt-get update` e instala de forma no interactiva (`DEBIAN_FRONTEND=noninteractive apt-get install -y`) los paquetes definidos en `instrucciones.txt` usando `su - root -c`.
2. **Transferencia segura**: Descomprime el `.tar.gz` correspondiente en un directorio temporal local y lo sube a `/tmp/kea_restore/` en el servidor destino mediante `scp`.
3. **Aplicación de configuración como `root`**:
   - Copia `kea-dhcp4.conf` a `/etc/kea/kea-dhcp4.conf`.
   - Copia `keepalived.conf` a `/etc/keepalived/keepalived.conf`.
   - Reemplaza `/etc/kea/tls` con el directorio TLS respaldado.
   - Copia `abrirtodo.sh` a `/home/<usuario>/abrirtodo.sh`, le asigna permisos de ejecución (`chmod +x`) y propietario, y lo ejecuta.
   - Elimina `/tmp/kea_restore`.
4. **Habilitación y arranque de servicios**: Ejecuta `systemctl enable --now` y `systemctl restart` sobre `kea-dhcp4-server.service`, `kea-ctrl-agent.service` y `keepalived.service`.

## Uso

```bash
./scripts/instalacion.sh --kea1 <IP_NUEVO_KEA1> --kea2 <IP_NUEVO_KEA2> --user usuario
```
