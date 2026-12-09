# 4. Comprobación de Servicios y Cortafuegos (`scripts/comprobacion.sh`)

El script `scripts/comprobacion.sh` automatiza las verificaciones recogidas en `instrucciones.txt` para confirmar que ambos nodos están sanos y comunicándose correctamente.

## Qué comprueba

En **KEA1** y **KEA2**:
- `systemctl status kea-dhcp4-server.service --no-pager`: Verifica que el servicio DHCPv4 está activo y sin errores.
- `systemctl status keepalived.service --no-pager`: Verifica el estado de VRRP / IP virtual.
- `iptables -L -n -t nat`: Comprueba las reglas de enmascaramiento (NAT).
- `iptables -L -n`: Verifica el filtrado aplicado en la tabla `filter`.

Desde **KEA1** hacia la red interna HA:
- `nmap -p 8000,8001 <HA_IP1> <HA_IP2>`: Confirma si los puertos de la API de `kea-ctrl-agent` están abiertos y respondiendo (por defecto `192.168.10.2` y `192.168.10.3`).
- `curl -m 3 -X POST -H "Content-Type: application/json" -d '{"command":"version-get"}' http://<HA_IP1>:8001/`: Prueba la consulta a la API sin certificado en el puerto `8001`.

## Uso

```bash
./scripts/comprobacion.sh --kea1 <IP_KEA1> --kea2 <IP_KEA2> --ha-ip1 192.168.10.2 --ha-ip2 192.168.10.3
```
