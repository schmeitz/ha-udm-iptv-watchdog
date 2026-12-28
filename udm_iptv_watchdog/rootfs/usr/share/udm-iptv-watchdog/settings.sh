#!/bin/sh
# Applies the IGMP proxy preferences of the app to udm-iptv on the gateway.
#
#   settings.sh <proxy> <quickleave>
#
#   proxy       keep | improxy | igmpproxy
#   quickleave  keep | on | off
#
# Only touches IPTV_IGMPPROXY_PROGRAM and IPTV_IGMPPROXY_DISABLE_QUICKLEAVE in
# the udm-iptv configuration, and restarts udm-iptv when something changed.
# The last line of the output is "settings=changed" or "settings=unchanged".

PROXY="${1:-keep}"
QUICKLEAVE="${2:-keep}"
CONF="${UDM_IPTV_CONF:-/etc/udm-iptv.conf}"

# Reads one value from the udm-iptv configuration. The file is read as data
# and never executed, so nothing in it can run as root through this script.
conf_get() {
    sed -n "s/^[[:space:]]*$1=//p" "$CONF" 2>/dev/null | tail -n 1 \
        | sed -e 's/[[:space:]]*$//' -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/"
}

log() {
    echo "[gateway] $*"
}

set_var() {
    sed -i "/^$1=/d" "$CONF"
    echo "$1=\"$2\"" >> "$CONF"
}

apt_install() {
    DEBIAN_FRONTEND=noninteractive apt-get install -y -q "$1" && return 0
    apt-get update -q || true
    DEBIAN_FRONTEND=noninteractive apt-get install -y -q "$1"
}

if [ ! -f "$CONF" ]; then
    log "no udm-iptv configuration found, proxy settings not applied"
    echo "settings=unchanged"
    exit 0
fi

cur_proxy=$(conf_get IPTV_IGMPPROXY_PROGRAM)
cur_proxy="${cur_proxy:-improxy}"
cur_quickleave=$(conf_get IPTV_IGMPPROXY_DISABLE_QUICKLEAVE)
changed=0

case "$PROXY" in
    igmpproxy)
        if [ "$cur_proxy" != "igmpproxy" ]; then
            if ! command -v igmpproxy >/dev/null 2>&1 && ! apt_install igmpproxy; then
                log "could not install igmpproxy, keeping $cur_proxy"
            else
                # Debian starts its own igmpproxy service; udm-iptv runs the proxy itself.
                systemctl disable --now igmpproxy 2>/dev/null || true
                set_var IPTV_IGMPPROXY_PROGRAM igmpproxy
                log "IGMP proxy changed from $cur_proxy to igmpproxy"
                changed=1
            fi
        fi
        ;;
    improxy)
        if [ "$cur_proxy" != "improxy" ]; then
            if command -v improxy >/dev/null 2>&1; then
                set_var IPTV_IGMPPROXY_PROGRAM improxy
                log "IGMP proxy changed from $cur_proxy to improxy"
                changed=1
            else
                log "improxy is not present on this gateway (it is part of the firmware), keeping $cur_proxy"
            fi
        fi
        ;;
esac

case "$QUICKLEAVE" in
    on)  want=false ;;
    off) want=true ;;
    *)   want="" ;;
esac
if [ -n "$want" ] && [ "$cur_quickleave" != "$want" ]; then
    set_var IPTV_IGMPPROXY_DISABLE_QUICKLEAVE "$want"
    log "quickleave turned $QUICKLEAVE"
    changed=1
fi

if [ "$changed" = "1" ]; then
    if systemctl restart udm-iptv; then
        log "udm-iptv restarted with the new proxy settings"
    else
        log "restart of udm-iptv failed after changing the proxy settings"
    fi
    echo "settings=changed"
else
    echo "settings=unchanged"
fi
exit 0
