# UDM IPTV Watchdog

## Nederlands

Houdt de tv werkend op een UniFi-gateway waarop
[udm-iptv](https://github.com/fabianishere/udm-iptv) draait.

Een firmware-update verwijdert udm-iptv van de gateway en dan doet de tv het
niet meer. Deze app controleert de gateway om de paar minuten via SSH, bewaart
een kopie van de udm-iptv-configuratie, en installeert en start udm-iptv
opnieuw zodra het is verdwenen.

De app heeft root-toegang via SSH tot je gateway nodig. Lees het tabblad
**Documentatie**, vooral het hoofdstuk Veiligheid, voordat je hem start.

## English

Keeps IPTV working on a UniFi gateway that uses
[udm-iptv](https://github.com/fabianishere/udm-iptv).

A firmware update removes udm-iptv from the gateway and the TV stops working.
This app checks the gateway over SSH every few minutes, keeps a copy of the
udm-iptv configuration, and reinstalls and restarts udm-iptv when it is gone.

The app needs root SSH access to your gateway. Read the **Documentation** tab,
in particular the security section, before you start it.

---

Bedacht en ontwikkeld door / conceived and developed by **ByteForge-M**
([github.com/schmeitz](https://github.com/schmeitz)), in samenwerking met /
in collaboration with **Claude** (Anthropic).
