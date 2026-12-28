# Changelog

## 0.1.5

Veiligheid en efficiëntie, na een volledige controle van de code. Plus een
dashboardkaart. / Security and efficiency, after a full review of the code.
Plus a dashboard card.

### Nederlands

**Veiliger**

- Het gedownloade udm-iptv-pakket wordt met een SHA-256-controlesom
  gecontroleerd voordat het wordt geïnstalleerd (ingebouwd voor 3.0.6, optie
  `udm_iptv_sha256` voor andere versies).
- De configuratie van udm-iptv op de gateway wordt als gegevens gelezen en
  niet meer uitgevoerd door de scripts van de app.
- Na een automatisch geaccepteerde nieuwe hostsleutel stuurt de app het
  wachtwoord niet meer naar de gateway, tot je de app herstart.
- De vingerafdruk van de hostsleutel van de gateway staat in het logboek als
  die nieuw of gewijzigd is.
- Adres, poort, gebruiker en versie worden gecontroleerd voordat ze in een
  commando terechtkomen.
- De tijdelijke kopie van de configuratie op de gateway staat nu in `/run`.
- Nieuw: `SECURITY.md` met hoe je een beveiligingsprobleem meldt.

**Betrouwbaarder**

- Mislukt een herstel, dan verdubbelt de wachttijd tot de volgende poging (tot
  hooguit een dag). De pogingen blijven bewaard als de app herstart.
- De app herstelt pas automatisch nadat hij udm-iptv één keer werkend heeft
  gezien.
- Alles wat op de gateway wordt uitgevoerd heeft een tijdslimiet.
- Na een herstel kijkt de app tot vier keer of het gelukt is.
- De opdracht `backup` bewaart alleen een configuratie die werkt.

**Efficiënter**

- Een gewone controle gebruikt één SSH-verbinding in plaats van drie; de
  configuratie wordt alleen opgehaald als die is gewijzigd.
- Een herhaalde opmerking over de proxy-instellingen komt één keer in het
  logboek.

**Nieuw**

- Een kant-en-klare dashboardkaart, in de handleiding en als bestand in
  `dashboard/`.

### English

**Safer**

- The downloaded udm-iptv package is verified with a SHA-256 checksum before
  it is installed (built in for 3.0.6, option `udm_iptv_sha256` for others).
- The udm-iptv configuration on the gateway is read as data and no longer
  executed by the scripts of this app.
- After a changed host key was accepted automatically, the password is no
  longer sent to the gateway until the app is restarted.
- The fingerprint of the gateway's host key is logged when new or changed.
- Address, port, user and version are validated before they end up in a
  command.
- The staged configuration on the gateway now lives in `/run`.
- New: `SECURITY.md` with how to report a security problem.

**More reliable**

- A failed repair doubles the wait until the next attempt (up to one day), and
  the attempts are remembered across restarts of the app.
- The app only repairs automatically after it has seen udm-iptv working once.
- Everything that runs on the gateway has a time limit.
- After a repair the app looks up to four times before calling it failed.
- The `backup` command only stores a configuration that is working.

**More efficient**

- A normal check uses one SSH connection instead of three; the configuration
  is only fetched when it changed.
- A repeated remark about the proxy settings is logged once.

**New**

- A ready-made dashboard card, in the documentation and as a file in
  `dashboard/`.

## 0.1.4

- New options `igmp_proxy` and `quickleave`: choose the IGMP proxy and turn
  quickleave on or off from the app. The default `keep` changes nothing.
- Documentation explains both, including the effect on zapping.

## 0.1.3

- Documentation: tested on a UCG Max, a UCG Ultra and a Dream Machine SE.
- No changes to how the app works.

## 0.1.2

- Notifications and status texts follow the language of Home Assistant
  (Dutch or English); the new option `language` can force one of them.
- Two harmless installer lines of udm-iptv 3.0.6 no longer show up in the log
  during a repair.
- Documentation: the IGMP proxy fallback and what has been tested.

## 0.1.1

- Fixed: the app restarted in a loop right after the first check, because the
  wait between checks was treated as an error.
- Added a safety pause: if the watchdog ever stops by itself, it waits 60
  seconds before it is restarted, so it cannot flood the gateway with logins.
- Fixed: commands sent with `hassio.app_stdin` did not reach the app.
- Repair now also handles a missing IGMP proxy: when improxy is gone and cannot be installed, udm-iptv is switched to igmpproxy.
- Added icon and logo.
- Documentation in Dutch and English.

## 0.1.0

First version.

- Health check of udm-iptv on the gateway over SSH: package, configuration,
  service, IGMP proxy and address of the IPTV interface.
- Automatic repair: reinstall of the official udm-iptv release, restore of the
  saved configuration, restart of the service.
- Backup of `/etc/udm-iptv.conf` while the gateway is healthy.
- SSH key generated in the app; optional password fallback that puts the key
  back after a firmware update removed it.
- Status entities and optional persistent notifications in Home Assistant.
- Commands `check`, `repair`, `reinstall` and `backup` through
  `hassio.app_stdin`.
