FROM ghcr.io/home-assistant/base:3.24

ARG BUILD_VERSION=dev

RUN apk add --no-cache \
        openssh-client-default \
        openssh-keygen \
        sshpass

COPY rootfs /

RUN chmod a+x /usr/bin/udm-iptv-watchdog

# Started as the container command (not as an s6 service) so that it receives
# the commands Home Assistant writes to the standard input of the app.
CMD [ "/usr/bin/udm-iptv-watchdog" ]

LABEL \
    io.hass.name="UDM IPTV Watchdog" \
    io.hass.description="Watches udm-iptv on a UniFi gateway and repairs it after a firmware update" \
    io.hass.type="app" \
    io.hass.version="${BUILD_VERSION}" \
    org.opencontainers.image.title="UDM IPTV Watchdog" \
    org.opencontainers.image.source="https://github.com/schmeitz/ha-udm-iptv-watchdog" \
    org.opencontainers.image.licenses="MIT"
