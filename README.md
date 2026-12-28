<p align="center">
  <img src=".github/social-preview.png" alt="UDM IPTV Watchdog" width="720">
</p>

<h1 align="center">UDM IPTV Watchdog</h1>

<p align="center">
  <strong>Home Assistant-app die de tv werkend houdt op een UniFi-gateway met udm-iptv</strong><br>
  <em>Home Assistant app that keeps IPTV working on a UniFi gateway with udm-iptv</em>
</p>

<p align="center">
  <a href="https://github.com/schmeitz/ha-udm-iptv-watchdog/releases"><img src="https://img.shields.io/github/v/release/schmeitz/ha-udm-iptv-watchdog?style=flat-square&color=18BCF2" alt="Release"></a>
  <img src="https://img.shields.io/badge/Home%20Assistant-app-18BCF2?style=flat-square&logo=homeassistant&logoColor=white" alt="Home Assistant app">
  <img src="https://img.shields.io/badge/aarch64-yes-0B2A4A?style=flat-square" alt="aarch64">
  <img src="https://img.shields.io/badge/amd64-yes-0B2A4A?style=flat-square" alt="amd64">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/schmeitz/ha-udm-iptv-watchdog?style=flat-square" alt="License"></a>
  <a href="https://github.com/schmeitz/ha-udm-iptv-watchdog/issues"><img src="https://img.shields.io/github/issues/schmeitz/ha-udm-iptv-watchdog?style=flat-square" alt="Issues"></a>
</p>

<p align="center">
  <a href="https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fschmeitz%2Fha-udm-iptv-watchdog"><img src="https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg" alt="Add repository to Home Assistant"></a>
</p>

<p align="center">
  <strong><a href="#nederlands">Nederlands</a></strong> · <strong><a href="#english">English</a></strong>
</p>

---

## Nederlands

Een Home Assistant-app (add-on) die de tv werkend houdt op een UniFi-gateway
waarop [udm-iptv](https://github.com/fabianishere/udm-iptv) draait.

| | |
| --- | --- |
| 🔍 **Bewaakt** | Controleert de gateway om de paar minuten via SSH |
| 💾 **Bewaart** | Houdt een kopie van je werkende udm-iptv-configuratie bij |
| 🛠️ **Herstelt** | Installeert udm-iptv opnieuw en zet je configuratie terug |
| 🔔 **Meldt** | Drie entiteiten en een melding in Home Assistant, in het Nederlands of Engels |
| ⚙️ **Stelt in** | Kies de IGMP-proxy en zet quickleave aan voor sneller zappen |
| 📊 **Toont** | Kant-en-klare [dashboardkaart](dashboard/card-nl.yaml) voor je Home Assistant-dashboard |
| 🔒 **Beveiligd** | Controleert het installatiepakket, beperkt herhaalde pogingen, zie [SECURITY.md](SECURITY.md) |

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
- Laat je de IGMP-proxy kiezen en quickleave aan- of uitzetten, wat het
  zappen merkbaar vlotter kan maken. Uitleg staat in de
  [handleiding](udm_iptv_watchdog/DOCS.md).
- Controleert het installatiepakket met een controlesom, herstelt pas nadat
  udm-iptv één keer werkend is gezien en wacht steeds langer na een mislukte
  poging.
- Levert een kant-en-klare [dashboardkaart](dashboard/card-nl.yaml) mee.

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

Vroege release. Getest op een UCG Max, UCG Ultra en Dream Machine SE. Op de UCG Max (firmware
6.0.19) is het herstel getest door udm-iptv te verwijderen; het gedrag na een echte firmware-update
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

| | |
| --- | --- |
| 🔍 **Watches** | Checks the gateway over SSH every few minutes |
| 💾 **Backs up** | Keeps a copy of your working udm-iptv configuration |
| 🛠️ **Repairs** | Reinstalls udm-iptv and restores your configuration |
| 🔔 **Reports** | Three entities and a notification in Home Assistant, in English or Dutch |
| ⚙️ **Tunes** | Choose the IGMP proxy and turn on quickleave for faster zapping |
| 📊 **Shows** | Ready-made [dashboard card](dashboard/card-en.yaml) for your Home Assistant dashboard |
| 🔒 **Secured** | Verifies the install package, limits repeated attempts, see [SECURITY.md](SECURITY.md) |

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
- Lets you choose the IGMP proxy and turn quickleave on or off, which can
  make zapping noticeably smoother. See the
  [documentation](udm_iptv_watchdog/DOCS.md).
- Verifies the install package with a checksum, only repairs after it has
  seen udm-iptv working once and waits longer after every failed attempt.
- Comes with a ready-made [dashboard card](dashboard/card-en.yaml).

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

Early release. Tested on a UCG Max, UCG Ultra and Dream Machine SE. On the UCG Max (firmware
6.0.19) the repair was tested by removing udm-iptv; the behaviour after a real firmware update has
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
