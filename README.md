# UDM IPTV Watchdog voor Home Assistant

**[Nederlands](#nederlands)** · **[English](#english)**

---

## Nederlands

Een Home Assistant-app (add-on) die de tv werkend houdt op een UniFi-gateway
waarop [udm-iptv](https://github.com/fabianishere/udm-iptv) draait.

### Het probleem

Met udm-iptv werkt de tv van aanbieders als KPN wanneer de UniFi-gateway
rechtstreeks op de glasvezel is aangesloten. Een firmware-update van UniFi OS
bouwt de systeempartitie van de gateway opnieuw op, en daarna is het pakket
udm-iptv verdwenen. De tv doet het niet meer tot iemand via SSH inlogt en de
installatie opnieuw uitvoert.

### Wat deze app doet

- Controleert de gateway om de paar minuten via SSH: pakket, configuratie,
  dienst, IGMP-proxy en het adres van de IPTV-interface.
- Bewaart een kopie van je werkende udm-iptv-configuratie.
- Ontbreekt udm-iptv of staat het stil, dan installeert de app de officiële
  release opnieuw, zet je configuratie terug en start de dienst.
- Toont de toestand in Home Assistant met drie entiteiten en kan na een herstel
  een melding maken.

### Installatie

[![Repository toevoegen aan Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fschmeitz%2Fha-udm-iptv-watchdog)

Of voeg `https://github.com/schmeitz/ha-udm-iptv-watchdog` handmatig toe onder
**Instellingen → Apps → App-store → ⋮ → Repositories** en installeer daarna
**UDM IPTV Watchdog**.

Het instellen, alle opties, de entiteiten en het oplossen van problemen staan
in de [handleiding](udm_iptv_watchdog/DOCS.md#nederlands).

### Vereisten

- Home Assistant OS of Supervised (`aarch64` of `amd64`).
- Een UniFi-gateway met UniFi OS 2 of nieuwer waarop udm-iptv al is
  geïnstalleerd en werkt, met SSH ingeschakeld.

### Veiligheid

De app heeft een SSH-sleutel met **root-toegang tot je gateway**. De sleutel
wordt op je eigen Home Assistant-server aangemaakt en verlaat die nooit, maar
wie de app, de opslag ervan of je Home Assistant-back-ups in handen heeft,
heeft ook je router in handen. Lees het hoofdstuk
[Veiligheid](udm_iptv_watchdog/DOCS.md#veiligheid) voordat je de app
installeert.

### Status

Vroege release. Controle en herstel zijn getest op een UCG Max (firmware
6.0.19) door udm-iptv te verwijderen; het gedrag na een echte firmware-update
is nog niet bevestigd. Ervaringen met andere apparaten en firmwareversies zijn welkom
via de [issues](https://github.com/schmeitz/ha-udm-iptv-watchdog/issues).

### Makers

Bedacht en ontwikkeld door **ByteForge-M**
([github.com/schmeitz](https://github.com/schmeitz)), gebouwd in samenwerking
met **Claude**, de AI-assistent van Anthropic.

[udm-iptv](https://github.com/fabianishere/udm-iptv) is geschreven door Fabian
Mastenbroek en anderen (GPL-2.0). Deze app bevat udm-iptv niet, maar downloadt
de officiële release op de gateway wanneer een herinstallatie nodig is.

Dit is een communityproject, niet verbonden aan Ubiquiti, KPN of het
udm-iptv-project.

### Licentie

[MIT](LICENSE)

---

## English

A Home Assistant app (add-on) that keeps IPTV working on a UniFi gateway that
uses [udm-iptv](https://github.com/fabianishere/udm-iptv).

### The problem

udm-iptv makes the IPTV of providers such as KPN work when the UniFi gateway is
connected directly to the fibre. A UniFi OS firmware update rebuilds the system
partition of the gateway, and afterwards the udm-iptv package is gone. The TV
stops working until someone logs in over SSH and runs the installer again.

### What this app does

- Checks the gateway over SSH every few minutes: package, configuration,
  service, IGMP proxy and the address of the IPTV interface.
- Keeps a copy of your working udm-iptv configuration.
- When udm-iptv is missing or stopped: reinstalls the official release,
  restores your configuration and restarts the service.
- Shows the state in Home Assistant with three entities and can create a
  notification after a repair.

### Installation

[![Add repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fschmeitz%2Fha-udm-iptv-watchdog)

Or add `https://github.com/schmeitz/ha-udm-iptv-watchdog` by hand under
**Settings → Apps → App store → ⋮ → Repositories**, then install
**UDM IPTV Watchdog**.

Setup, all options, the entities and troubleshooting are described in the
[documentation](udm_iptv_watchdog/DOCS.md#english).

### Requirements

- Home Assistant OS or Supervised (`aarch64` or `amd64`).
- A UniFi gateway on UniFi OS 2 or newer with udm-iptv already installed and
  working, and SSH enabled.

### Security

The app holds an SSH key with **root access to your gateway**. The key is
generated on your own Home Assistant server and never leaves it, but anyone who
controls the app, its storage or your Home Assistant backups controls your
router. Read the [Security](udm_iptv_watchdog/DOCS.md#security) section before
installing.

### Status

Early release. Checking and repairing were tested on a UCG Max (firmware
6.0.19) by removing udm-iptv; the behaviour after a real firmware update has
not been confirmed yet. Reports from other devices and firmware versions are welcome
through the [issues](https://github.com/schmeitz/ha-udm-iptv-watchdog/issues).

### Credits

Conceived and developed by **ByteForge-M**
([github.com/schmeitz](https://github.com/schmeitz)), built in collaboration
with **Claude**, the AI assistant by Anthropic.

[udm-iptv](https://github.com/fabianishere/udm-iptv) is written by Fabian
Mastenbroek and contributors (GPL-2.0). This app does not contain udm-iptv; it
downloads the official release on the gateway when a reinstall is needed.

This is a community project, not affiliated with Ubiquiti, KPN or the udm-iptv
project.

### License

[MIT](LICENSE)
