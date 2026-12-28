# Security policy

UDM IPTV Watchdog holds an SSH key with root access to a UniFi gateway, so
security reports are taken seriously.

## Reporting a vulnerability

Please do **not** open a public issue for a security problem.

Use GitHub's private reporting instead: open the **Security** tab of this
repository and choose **Report a vulnerability**. If that button is not
available, open an issue that only says you have a security report and how you
can be reached; do not include details.

You can expect a first reaction within a week. Please give a fix reasonable
time before publishing details.

## Supported versions

Only the latest release receives security fixes.

## What the app has access to

- Root on the gateway, through an SSH key that is generated on your own Home
  Assistant server and never leaves it.
- The Home Assistant API, to set three entities and create notifications.

The **Security** section of the
[documentation](udm_iptv_watchdog/DOCS.md) describes the trade-offs and how to
limit the key on the gateway.

---

# Beveiligingsbeleid

Meld een beveiligingsprobleem **niet** in een openbaar issue. Gebruik het
tabblad **Security** van deze repository en kies **Report a vulnerability**.
Alleen de laatste release krijgt beveiligingsupdates.
