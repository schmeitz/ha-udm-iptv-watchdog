#!/bin/sh
# Runs ON THE GATEWAY (piped over SSH). Repairs udm-iptv.
#
#   repair.sh <mode> <version> [sha256]
#
#   restart    restart (and enable) the udm-iptv service
#   restore    put the staged configuration back, then restart
#   reinstall  reinstall the official udm-iptv release package, put the
#              staged configuration back, then restart
#
# The watchdog uploads the last known-good configuration to $STAGED before
# calling "restore" or "reinstall".

set -u

MODE="${1:-restart}"
VERSION="${2:-3.0.6}"
SHA256="${3:-none}"
CONF=/etc/udm-iptv.conf
STAGED=/run/udm-iptv-watchdog.conf

log() { echo "[gateway] $*"; }

# Reads one value from the udm-iptv configuration. The file is read as data
# and never executed, so nothing in it can run as root through this script.
conf_get() {
    sed -n "s/^[[:space:]]*$1=//p" "$CONF" 2>/dev/null | tail -n 1 \
        | sed -e 's/[[:space:]]*$//' -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/"
}


restore_conf() {
    if [ -s "$STAGED" ]; then
        cp "$STAGED" "$CONF" && chmod 644 "$CONF" && log "configuration restored to $CONF"
    fi
}

cleanup() {
    rm -f "$STAGED"
    [ -n "${tmp:-}" ] && rm -rf "$tmp"
}
trap cleanup EXIT

case "$MODE" in
    restart|restore|reinstall) ;;
    *) log "unknown mode: $MODE"; exit 2 ;;
esac

if [ "$MODE" != "restart" ] && [ ! -s "$STAGED" ]; then
    log "no staged configuration found, refusing to $MODE"
    exit 3
fi

if [ "$MODE" = "reinstall" ]; then
    # The package's debconf script reads an existing configuration file and
    # reuses its values, so the file has to be in place before installing.
    restore_conf

    tmp=$(mktemp -d)
    chmod 755 "$tmp"
    url="https://github.com/fabianishere/udm-iptv/releases/download/v${VERSION}/udm-iptv_${VERSION}_all.deb"
    log "downloading $url"
    if ! curl -fsSL --proto =https --proto-redir =https --tlsv1.2 --retry 3 --connect-timeout 15 --max-time 180 -o "$tmp/udm-iptv.deb" "$url"; then
        log "download failed"
        exit 10
    fi
    if [ "$SHA256" != "none" ]; then
        got=$(sha256sum "$tmp/udm-iptv.deb" | cut -d" " -f1)
        if [ "$got" != "$SHA256" ]; then
            log "checksum of the downloaded package does not match, refusing to install it"
            log "expected $SHA256"
            log "got      $got"
            exit 14
        fi
        log "checksum of the package verified"
    fi
    chown _apt:root "$tmp" "$tmp/udm-iptv.deb" 2>/dev/null || true

    export DEBIAN_FRONTEND=noninteractive
    if command -v debconf-set-selections >/dev/null 2>&1; then
        # udm-iptv 3.0.6 aborts when no profile was ever chosen. "custom"
        # keeps the values taken from the configuration file.
        echo "udm-iptv udm-iptv/profile select custom" | debconf-set-selections || true
    fi

    apt-get update -q || log "apt-get update failed, continuing"
    if ! apt-get install -y -q \
            -o Acquire::AllowUnsizedPackages=1 \
            -o Dpkg::Options::=--force-confdef \
            -o Dpkg::Options::=--force-confold \
            "$tmp/udm-iptv.deb"; then
        log "package installation failed"
        exit 11
    fi
    log "package udm-iptv $VERSION installed"
fi

if [ "$MODE" != "restart" ]; then
    # The package's postinst rewrites the file from debconf answers; the
    # staged copy is the known-good one, so it goes back last.
    restore_conf
fi

# The IGMP proxy is not part of udm-iptv. improxy ships with the UniFi OS
# firmware and cannot be installed with apt; igmpproxy comes from Debian.
# When the configured proxy is missing, install it if apt offers it and
# otherwise switch udm-iptv to igmpproxy, so the service can start again.
apt_install() {
    DEBIAN_FRONTEND=noninteractive apt-get install -y -q "$1" && return 0
    apt-get update -q || true
    DEBIAN_FRONTEND=noninteractive apt-get install -y -q "$1"
}

proxy=$(conf_get IPTV_IGMPPROXY_PROGRAM)
[ "$proxy" = "igmpproxy" ] || proxy=improxy
if ! command -v "$proxy" >/dev/null 2>&1; then
    log "IGMP proxy $proxy is missing"
    if [ "$proxy" = "improxy" ] && ! apt_install improxy; then
        log "improxy cannot be installed (it is part of the firmware); switching to igmpproxy"
        proxy=igmpproxy
    fi
    if [ "$proxy" = "igmpproxy" ]; then
        if ! command -v igmpproxy >/dev/null 2>&1 && ! apt_install igmpproxy; then
            log "could not install igmpproxy"
            exit 13
        fi
        # Debian starts its own igmpproxy service; udm-iptv runs the proxy itself.
        systemctl disable --now igmpproxy 2>/dev/null || true
        sed -i '/^IPTV_IGMPPROXY_PROGRAM=/d' "$CONF"
        echo 'IPTV_IGMPPROXY_PROGRAM="igmpproxy"' >> "$CONF"
        log "udm-iptv now uses igmpproxy (IPTV_IGMPPROXY_PROGRAM in $CONF)"
    fi
fi

systemctl daemon-reload 2>/dev/null || true
systemctl enable udm-iptv 2>/dev/null || log "could not enable udm-iptv"
if ! systemctl restart udm-iptv; then
    log "service restart failed"
    exit 12
fi
log "service udm-iptv restarted"
exit 0
