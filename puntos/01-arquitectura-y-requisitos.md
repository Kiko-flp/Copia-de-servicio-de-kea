# 1. Arquitectura y Requisitos del Sistema

Este sistema implementa un servicio DHCP en alta disponibilidad (HA) formado por dos nodos: **KEA1** y **KEA2**.

## Paquetes instalados en cada nodo

De acuerdo con `instrucciones.txt`, ambos servidores requieren los siguientes paquetes:

- **`kea-dhcp4-server`**: Servidor DHCPv4 principal.
- **`kea-ctrl-agent`**: Agente de control REST/HTTP (puertos `8000`/`8001`) usado para la sincronización HA entre KEA1 y KEA2 y consultas a la API.
- **`keepalived`**: Gestiona la IP virtual flotante (VRRP) para garantizar la conmutación por fallo (*failover*).
- **`conntrackd` y `conntrack`**: Sincronización y seguimiento de estados de conexiones entre nodos.
- **`nftables`**: Marco de filtrado de paquetes y NAT en el kernel Linux.
- **`chrony`**: Sincronización horaria NTP (crítica para la coherencia de concesiones DHCP y certificados TLS en HA).
- **`socat`, `jq`, `tcpdump`**: Herramientas auxiliares de diagnóstico (sockets, parseo JSON para la API de Kea y captura de tráfico).

## Requisitos en el equipo de administración

Desde el equipo donde ejecutas los scripts necesitas tener instalados:

```bash
sudo apt update && sudo apt install -y sshpass openssh-client tar
```
