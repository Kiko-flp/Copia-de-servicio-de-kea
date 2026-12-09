# Copias y Despliegue de Servidores KEA DHCP HA

Repositorio con los scripts necesarios para realizar copias de seguridad, instalar/restaurar y comprobar dos servidores KEA DHCP en alta disponibilidad (`KEA1` y `KEA2`) con `keepalived`, `kea-ctrl-agent` y reglas `iptables`.

## Estructura del repositorio

- `copiaskeas.sh`: Descarga los archivos de configuracion (`/etc/kea/kea-dhcp4.conf`, `/etc/keepalived/keepalived.conf`, `/home/<usuario>/abrirtodo.sh` y `/etc/kea/tls`) desde los servidores origen y los comprime en `kea1/kea1_backup.tar.gz` y `kea2/kea2_backup.tar.gz`.
- `instalacion.sh`: Instala los paquetes necesarios en los nuevos servidores (`keepalived`, `conntrackd`, `conntrack`, `nftables`, `kea-dhcp4-server`, `chrony`, `socat`, `jq`, `tcpdump`, `kea-ctrl-agent`), restaura las copias de seguridad en sus rutas del sistema, ejecuta `abrirtodo.sh` y habilita/reinicia los servicios.
- `comprobacion.sh`: Verifica el estado de `kea-dhcp4-server.service` y `keepalived.service`, las tablas `iptables` (`nat` y `filter`), los puertos `8000` y `8001` con `nmap` y la API de KEA con `curl`.
- `instrucciones.txt`: Notas originales de instalacion, comprobacion y rutas de archivos.
- `kea1/` y `kea2/`: Directorios destino para las copias comprimidas (ignoradas en Git mediante `.gitignore` para no subir certificados ni claves privadas a GitHub).

## Requisitos previos en el equipo desde el que se ejecutan los scripts

- `bash`
- `sshpass`
- `openssh-client` (`ssh`, `scp`)
- `tar`

En Debian/Ubuntu:

```bash
sudo apt update && sudo apt install -y sshpass openssh-client tar
```

## Uso

Primero, da permisos de ejecucion a los scripts (si no los tienen ya):

```bash
chmod +x copiaskeas.sh instalacion.sh comprobacion.sh
```

### 1. Hacer copia de seguridad de los servidores actuales

Puedes ejecutarlo de forma interactiva (te pedira las IPs, usuario y contrasena):

```bash
./copiaskeas.sh
```

O pasando los parametros directamente:

```bash
./copiaskeas.sh --kea1 172.26.10.168 --kea2 172.26.11.27 --user usuario
```

### 2. Instalar y restaurar en los nuevos servidores

De forma interactiva:

```bash
./instalacion.sh
```

O especificando los servidores por parametros:

```bash
./instalacion.sh --kea1 <IP_NUEVO_KEA1> --kea2 <IP_NUEVO_KEA2> --user usuario
```

### 3. Comprobar servicios y conectividad

```bash
./comprobacion.sh --kea1 <IP_KEA1> --kea2 <IP_KEA2> --ha-ip1 192.168.10.2 --ha-ip2 192.168.10.3
```

Para ver todas las opciones disponibles de cualquier script, ejecuta `--help` (por ejemplo, `./instalacion.sh --help`).
