# 2. Copia de Seguridad (`scripts/copiaskeas.sh`)

El script `scripts/copiaskeas.sh` extrae los archivos críticos de ambos servidores origen (`KEA1` y `KEA2`) y los guarda comprimidos en `backups/kea1/kea1_backup.tar.gz` y `backups/kea2/kea2_backup.tar.gz`.

## Archivos respaldados

Para cada nodo se copian las siguientes rutas:

1. `/etc/kea/kea-dhcp4.conf`: Configuración principal del servidor DHCPv4 (subredes, rangos, opciones y parámetros de alta disponibilidad).
2. `/etc/keepalived/keepalived.conf`: Configuración VRRP de `keepalived` (prioridades, interfaz, IP virtual y scripts de comprobación).
3. `/home/<usuario>/abrirtodo.sh`: Script de reglas de cortafuegos/enmascaramiento (`iptables`).
4. `/etc/kea/tls`: Directorio completo con los certificados y claves TLS empleados para la comunicación segura de la API de Kea.

## Uso

```bash
./scripts/copiaskeas.sh --kea1 <IP_KEA1_ORIGEN> --kea2 <IP_KEA2_ORIGEN> --user usuario
```

Si omites las opciones, el script te pedirá las IPs, el usuario y la contraseña SSH de forma interactiva.

> **Nota de seguridad**: La carpeta `backups/` está excluida en `.gitignore` para no subir nunca claves privadas ni certificados TLS a GitHub.
