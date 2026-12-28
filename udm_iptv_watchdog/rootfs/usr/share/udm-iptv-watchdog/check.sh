#!/bin/sh
# Runs ON THE GATEWAY (piped over SSH). Read-only health probe for udm-iptv.
# Prints key=value lines that the watchdog parses. Changes nothing.

CONF=/etc/udm-iptv.conf

# Reads one value from the udm-iptv configuration. The file is read as data
# and never executed, so nothing in it can run as root through this script.
conf_get() {
    sed -n "s/^[[:space:]]*$1=//p" "$CONF" 2>/dev/null | tail -n 1 \
        | sed -e 's/[[:space:]]*$//' -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/"
}

pkg=0
version=""
if [ "$(dpkg-query -W -f='${Status}' udm-iptv 2>/dev/null)" = "install ok installed" ]; then
    pkg=1
    version=$(dpkg-query -W -f='${Version}' udm-iptv 2>/dev/null)
fi

conf=0
confsum=""
if [ -s "$CONF" ]; then
    conf=1
    confsum=$(sha256sum "$CONF" 2>/dev/null | cut -d" " -f1)
    IPTV_WAN_VLAN=$(conf_get IPTV_WAN_VLAN)
    IPTV_WAN_VLAN_INTERFACE=$(conf_get IPTV_WAN_VLAN_INTERFACE)
    IPTV_WAN_INTERFACE=$(conf_get IPTV_WAN_INTERFACE)
fi

if [ "${IPTV_WAN_VLAN:-0}" -gt 0 ] 2>/dev/null; then
    iface="${IPTV_WAN_VLAN_INTERFACE:-iptv}"
else
    iface="${IPTV_WAN_INTERFACE:-}"
fi

active=$(systemctl is-active udm-iptv 2>/dev/null)
enabled=$(systemctl is-enabled udm-iptv 2>/dev/null)

proxy=""
for name in improxy igmpproxy; do
    if pgrep -x "$name" >/dev/null 2>&1; then
        proxy="$name"
        break
    fi
done

addr=""
if [ -n "$iface" ]; then
    addr=$(ip -4 -o addr show dev "$iface" 2>/dev/null | awk '{print $4; exit}')
fi

firmware=""
if command -v ubnt-device-info >/dev/null 2>&1; then
    firmware=$(ubnt-device-info firmware 2>/dev/null)
fi

echo "pkg=$pkg"
echo "version=$version"
echo "conf=$conf"
echo "iface=$iface"
echo "active=${active:-unknown}"
echo "enabled=${enabled:-unknown}"
echo "proxy=$proxy"
echo "addr=$addr"
echo "firmware=$firmware"
echo "confsum=$confsum"
echo "probe=done"
