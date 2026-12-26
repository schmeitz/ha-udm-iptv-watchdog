# Changelog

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
