#!/bin/sh
# Aimesh_Rmel / nodeagent - se ejecuta EN un nodo AiMesh (lo lanza el router por dbclient).
# Emite UN objeto JSON con el estado del nodo. No recibe argumentos.
# Parte del addon AiMesh (DIAZGZA / asus_scripts-rmel). Solo lectura del nodo.
export PATH=/sbin:/bin:/usr/sbin:/usr/bin:$PATH
e(){ printf '%s' "$1" | tr -d '\000-\037' | sed 's/\\/\\\\/g;s/"/\\"/g;s#<#\\u003c#g'; }
N(){ case "$1" in ''|*[!0-9-]*) printf '%s' "${2:-0}";; *) printf '%s' "$1";; esac; }

MODEL=$(nvram get productid 2>/dev/null)
FW="$(nvram get firmver).$(nvram get buildno)_$(nvram get extendno)"
REMODE=$(N "$(nvram get re_mode)")
IP=$(nvram get lan_ipaddr 2>/dev/null)
MAC=$(nvram get lan_hwaddr 2>/dev/null)
UP=$(N "$(cut -d. -f1 /proc/uptime 2>/dev/null)")
GW=$(ip route 2>/dev/null | awk '/^default/{print $3; exit}')
W24=$(nvram get wl0_ifname 2>/dev/null); W5=$(nvram get wl1_ifname 2>/dev/null); W6=$(nvram get wl2_ifname 2>/dev/null)
CPU=$(awk '{printf "%d", ($1/'"$(grep -c ^processor /proc/cpuinfo 2>/dev/null || echo 1)"')*100/ (1)}' /proc/loadavg 2>/dev/null)
MEMF=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo 2>/dev/null)
MEMT=$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo 2>/dev/null)
TEMP=$(for t in /sys/class/thermal/thermal_zone0/temp; do [ -f "$t" ] && awk '{printf "%d", $1>1000?$1/1000:$1}' "$t"; done)

# ---- puertos Ethernet + contadores ----
PORTS=$(for d in /sys/class/net/eth*; do
  [ -d "$d" ] || continue; en=$(basename "$d")
  wifi=0; for w in "$W24" "$W5" "$W6"; do [ "$en" = "$w" ] && wifi=1; done
  s="$d/statistics"
  printf ',{"if":"%s","wifi":%s,"op":"%s","sp":%s,"rxp":%s,"txp":%s,"rxe":%s,"txe":%s,"col":%s,"rxb":%s,"txb":%s}' \
    "$en" "$wifi" "$(e "$(cat "$d/operstate" 2>/dev/null)")" "$(N "$(cat "$d/speed" 2>/dev/null)")" \
    "$(N "$(cat "$s/rx_packets" 2>/dev/null)")" "$(N "$(cat "$s/tx_packets" 2>/dev/null)")" \
    "$(N "$(cat "$s/rx_errors" 2>/dev/null)")" "$(N "$(cat "$s/tx_errors" 2>/dev/null)")" \
    "$(N "$(cat "$s/collisions" 2>/dev/null)")" \
    "$(N "$(cat "$s/rx_bytes" 2>/dev/null)")" "$(N "$(cat "$s/tx_bytes" 2>/dev/null)")"
done | sed 's/^,//')

# ---- map puerto_bridge -> ifname (para el FDB). port_no viene en hex (0x..), brctl lo da en decimal ----
PMAP=$(for b in /sys/class/net/br0/brif/*; do [ -d "$b" ] || continue; pn=$(cat "$b/port_no" 2>/dev/null); [ -n "$pn" ] || continue; pn=$((pn)) 2>/dev/null; printf '%s:%s ' "$pn" "$(basename "$b")"; done)
portif(){ for kv in $PMAP; do [ "${kv%%:*}" = "$1" ] && { printf '%s' "${kv#*:}"; return; }; done; }
arpip(){ awk -v m="$1" 'NR>1 && tolower($4)==tolower(m){print $1; exit}' /proc/net/arp 2>/dev/null; }
# puerto de subida (backhaul): aquel por el que se aprende la MAC de la puerta de enlace; se excluye de los clientes
GM=$(awk -v ip="$GW" 'NR>1 && $1==ip{print $4; exit}' /proc/net/arp 2>/dev/null)
UPPORT=$(brctl showmacs br0 2>/dev/null | awk -v m="$GM" 'NR>1 && tolower($2)==tolower(m){print $1; exit}')
UPIF=$(portif "$UPPORT")

# ---- clientes WiFi con stats (wl sta_info) ----
wifi(){ # $1 iface  $2 banda  -> imprime  MAC<TAB>{json}  por cliente (una linea)
  [ -n "$1" ] || return
  for mac in $(wl -i "$1" assoclist 2>/dev/null | awk '{print $2}'); do
    [ -n "$mac" ] || continue
    i=$(wl -i "$1" sta_info "$mac" 2>/dev/null)
    printf '%s\t{"mac":"%s","ip":"%s","band":"%s","t":%s,"rssi":%s,"rtx":%s,"rrx":%s,"txp":%s,"txb":%s,"rxp":%s,"rxb":%s,"retry":%s}\n' \
      "$mac" "$(e "$mac")" "$(e "$(arpip "$mac")")" "$2" \
      "$(N "$(echo "$i" | awk '/in network/{print $3;exit}')")" \
      "$(N "$(echo "$i" | awk '/smoothed rssi:/{print $3;exit}')")" \
      "$(N "$(echo "$i" | awk '/rate of last tx pkt:/{print $6;exit}')")" \
      "$(N "$(echo "$i" | awk '/rate of last rx pkt:/{print $6;exit}')")" \
      "$(N "$(echo "$i" | awk '/tx total pkts:/{print $4;exit}')")" \
      "$(N "$(echo "$i" | awk '/tx total bytes:/{print $4;exit}')")" \
      "$(N "$(echo "$i" | awk '/rx data pkts:/{print $4;exit}')")" \
      "$(N "$(echo "$i" | awk '/rx data bytes:/{print $4;exit}')")" \
      "$(N "$(echo "$i" | awk '/tx pkts retries:/{print $4;exit}')")"
  done
}
# recorre cada unidad de radio y SUS VIFS (wlX.Y); en algunos modelos los clientes cuelgan de las vifs, no de la radio base
WC=$(for u in 0 1 2 3; do
  base=$(nvram get wl${u}_ifname); [ -n "$base" ] || continue
  case "$(nvram get wl${u}_nband)" in 1) bd=5G;; 2) bd=2.4G;; 4) bd=6G;; *) bd="?";; esac
  for IF in "$base" "wl${u}.1" "wl${u}.2" "wl${u}.3"; do
    [ "$IF" = "$base" ] || [ -d "/sys/class/net/$IF" ] || continue
    wifi "$IF" "$bd"
  done
done | awk -F'\t' '$1!="" && !seen[tolower($1)]++{out=out (out?",":"") $2} END{printf "%s", out}')

# ---- clientes cableados (FDB en puertos fisicos, no-wifi, no-local) ----
WIRED=$(brctl showmacs br0 2>/dev/null | awk 'NR>1 && $3=="no"{print $1" "$2}' | while read -r pno mac; do
  ifn=$(portif "$pno")
  case "$ifn" in eth[0-9]|eth[0-9][0-9]) ;; *) continue;; esac   # solo puertos fisicos (excluye wl0.x y radios no-eth)
  case "$ifn" in "$W24"|"$W5"|"$W6"|"$UPIF") continue;; esac     # excluye radios y el puerto de subida (backhaul)
  printf ',{"mac":"%s","ip":"%s","port":"%s"}' "$(e "$mac")" "$(e "$(arpip "$mac")")" "$(e "$ifn")"
done | sed 's/^,//')

# ---- USB montado ----
USB=$(awk '$2 ~ /^\/tmp\/mnt\// && $2 != "/tmp/mnt" && $2 != "/tmp/mnt/defaults"{print $1" "$2" "$3}' /proc/mounts 2>/dev/null | while read -r dev mp fs; do
  du=$(df -h "$mp" 2>/dev/null | awk 'END{print $2"|"$3"|"$5}')
  printf ',{"dev":"%s","mp":"%s","fs":"%s","size":"%s","used":"%s","pct":"%s"}' \
    "$(e "$dev")" "$(e "$mp")" "$(e "$fs")" "$(e "$(echo "$du"|cut -d'|' -f1)")" "$(e "$(echo "$du"|cut -d'|' -f2)")" "$(e "$(echo "$du"|cut -d'|' -f3)")"
done | sed 's/^,//')

# ---- servicios avanzados (entware + procesos clave del nodo) ----
ENT=0; [ -d /opt/bin ] && [ -n "$(ls -A /opt/bin 2>/dev/null)" ] && ENT=1
SVC=$(for p in httpd dropbear dnsmasq wlceventd roamast bsd amas_lib amas_lanctrl cfg_client conn_diag; do pidof "$p" >/dev/null 2>&1 && printf ',"%s"' "$(e "$p")"; done | sed 's/^,//')

printf '{"model":"%s","fw":"%s","remode":%s,"ip":"%s","mac":"%s","up":%s,"gw":"%s","uplink":"%s","cpu":%s,"memf":%s,"memt":%s,"temp":%s,"ent":%s,"ports":[%s],"wifi":[%s],"wired":[%s],"usb":[%s],"svc":[%s]}' \
  "$(e "$MODEL")" "$(e "$FW")" "$REMODE" "$(e "$IP")" "$(e "$MAC")" "$UP" "$(e "$GW")" "$(e "$UPIF")" "$(N "$CPU")" "$(N "$MEMF")" "$(N "$MEMT")" "$(N "$TEMP")" "$ENT" "$PORTS" "$WC" "$WIRED" "$USB" "$SVC"
