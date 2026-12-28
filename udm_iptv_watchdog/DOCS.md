# UDM IPTV Watchdog

**[Nederlands](#nederlands)** · **[English](#english)**

---

## Nederlands

Deze app houdt de tv werkend op een UniFi-gateway waarop
[udm-iptv](https://github.com/fabianishere/udm-iptv) van Fabian Mastenbroek
draait.

Een firmware-update van UniFi OS bouwt de systeempartitie van de gateway
opnieuw op. Het pakket udm-iptv, en soms ook de configuratie, is daarna weg en
de tv doet het niet meer tot iemand inlogt en de installatie opnieuw uitvoert.
Deze app doet dat voor je: hij controleert de gateway via SSH en herstelt
udm-iptv als het ontbreekt of stilstaat.

### Wat de app doet

Elk controle-interval (standaard 5 minuten) logt de app in op de gateway en
kijkt naar vijf dingen:

1. Is het pakket `udm-iptv` geïnstalleerd?
2. Bestaat `/etc/udm-iptv.conf`?
3. Is de dienst `udm-iptv` actief?
4. Draait de IGMP-proxy (`improxy` of `igmpproxy`)?
5. Heeft de IPTV-interface een IPv4-adres?

Zolang alles in orde is, bewaart de app een kopie van `/etc/udm-iptv.conf` in
zijn eigen opslag. Is er iets mis, dan herstelt hij het kleinste dat het
probleem oplost:

| Probleem                  | Herstel                                                         |
| ------------------------- | --------------------------------------------------------------- |
| Pakket ontbreekt          | De officiële udm-iptv-release opnieuw installeren, de bewaarde configuratie terugzetten, de dienst starten |
| Configuratie ontbreekt    | De bewaarde configuratie terugzetten, de dienst herstarten      |
| Dienst of proxy gestopt   | De dienst herstarten                                            |
| Geen adres op de IPTV-interface | De dienst herstarten                                      |

De app is daarbij voorzichtig:

- Hij herstelt pas automatisch nadat hij udm-iptv één keer werkend heeft
  gezien en er dus een back-up van de configuratie is.
- Mislukt een herstel, dan verdubbelt de wachttijd tot de volgende poging,
  tot hooguit een dag. Zodra alles weer werkt, begint de telling opnieuw.
- Na een herstel kijkt hij tot vier keer of het gelukt is voordat hij het
  als mislukt meldt.
- Een gewone controle kost één SSH-verbinding; de configuratie wordt alleen
  opgehaald als die is gewijzigd.

### Vereisten

- Home Assistant OS of Home Assistant Supervised (apps bestaan niet op een
  installatie met Home Assistant Container of Core).
- Een UniFi-gateway met UniFi OS 2 of nieuwer waarop udm-iptv **al is
  geïnstalleerd en werkt**. De app herstelt een bestaande opzet; de eerste
  installatie doet hij niet.
- SSH ingeschakeld op de gateway (instellingen van de UniFi OS-console) en het
  SSH-wachtwoord bij de hand voor het eenmalige instellen.
- De Home Assistant-server moet de gateway kunnen bereiken op de SSH-poort.

### Installatie

1. Voeg deze repository toe aan de app-store: **Instellingen → Apps →
   App-store → ⋮ → Repositories**, en voeg
   `https://github.com/schmeitz/ha-udm-iptv-watchdog` toe.
2. Installeer **UDM IPTV Watchdog**.
3. Vul op het tabblad **Configuratie** bij **Adres van de gateway** het adres
   van je gateway in en sla op.
4. Start de app en open het tabblad **Logboek**. De app toont zijn publieke
   SSH-sleutel: één regel die begint met `ssh-ed25519`.
5. Geef die sleutel toegang tot de gateway. Dat kan op twee manieren:
   - **Handmatig.** Log in op de gateway (`ssh root@<gateway>`) en voer uit,
     met de volledige regel uit het logboek tussen de aanhalingstekens:

     ```sh
     mkdir -p ~/.ssh && echo "ssh-ed25519 AAAA... udm-iptv-watchdog" >> ~/.ssh/authorized_keys
     ```

   - **Automatisch.** Vul **SSH-wachtwoord** in bij de configuratie en herstart
     de app. Hij logt één keer in met het wachtwoord en plaatst de sleutel
     zelf.
6. Controleer het logboek. Je hoort `Configuration of udm-iptv backed up` te
   zien en de sensor `sensor.udm_iptv_watchdog_status` staat op `ok`.

Die eerste back-up is belangrijk: zonder back-up kan de app je instellingen na
een firmware-update niet terugzetten.

### Configuratie

| Optie | Standaard | Betekenis |
| ----- | --------- | --------- |
| `gateway_host` | `192.168.1.1` | IP-adres of hostnaam van de gateway |
| `gateway_port` | `22` | SSH-poort |
| `gateway_user` | `root` | SSH-gebruiker |
| `gateway_password` | leeg | Optionele reserve als de sleutel wordt geweigerd, zie hieronder |
| `check_interval` | `300` | Seconden tussen twee controles (60 tot 86400) |
| `auto_repair` | `true` | Automatisch herstellen; bij `false` meldt de app alleen |
| `repair_cooldown` | `900` | Minimaal aantal seconden tussen automatische herstelpogingen. Na elke mislukte poging verdubbelt de wachttijd, tot hooguit een dag |
| `udm_iptv_version` | `3.0.6` | udm-iptv-release die wordt geïnstalleerd als het pakket ontbreekt |
| `udm_iptv_sha256` | leeg | SHA-256-controlesom van het pakket. Alleen nodig voor een andere versie dan 3.0.6; die van 3.0.6 kent de app zelf |
| `accept_changed_host_key` | `false` | Blijven werken als de SSH-hostsleutel van de gateway is veranderd |
| `notifications` | `true` | Blijvende melding na een herstel of een fout |
| `language` | `auto` | Taal van meldingen en statusteksten: `auto` volgt de taal van Home Assistant, of kies `nl` of `en`. Het logboek blijft Engels |
| `igmp_proxy` | `keep` | IGMP-proxy die udm-iptv gebruikt: `keep` verandert niets, of kies `improxy` of `igmpproxy`. Zie hieronder |
| `quickleave` | `keep` | Quickleave: `keep` verandert niets, `on` voor sneller zappen, `off` bij meerdere tv-ontvangers. Zie hieronder |

#### IGMP-proxy en quickleave

udm-iptv laat het tv-verkeer doorgeven door een IGMP-proxy. Er zijn er twee:
`improxy`, die bij de firmware van UniFi hoort en de standaard is, en
`igmpproxy` uit Debian. Beide werken; welke het prettigst zapt verschilt per
situatie.

**Quickleave** bepaalt wat er gebeurt als je wegzapt. Staat het aan, dan wordt
de oude zender direct afgemeld bij je provider. Staat het uit, dan blijft de
oude stream nog even binnenkomen naast de nieuwe, wat zappen trager of
haperig kan maken.

- **Eén tv-ontvanger:** zet `quickleave` op `on`.
- **Meerdere ontvangers:** kijken twee ontvangers naar dezelfde zender en
  zapt er één weg, dan kan het beeld op de andere kort stilvallen. Gebeurt
  dat, zet `quickleave` dan op `off`.

Goed om te weten: als de instelling in udm-iptv niet is ingevuld, staat
quickleave bij `improxy` uit en bij `igmpproxy` aan. Een wissel van proxy kan
het zappen dus merkbaar veranderen. Met `on` of `off` leg je het vast.

Met `keep` (de standaard) blijft de app van deze instellingen af. Kies je iets
anders, dan past de app bij de eerstvolgende controle twee regels aan in
`/etc/udm-iptv.conf` op de gateway (`IPTV_IGMPPROXY_PROGRAM` en
`IPTV_IGMPPROXY_DISABLE_QUICKLEAVE`) en herstart udm-iptv. De tv valt daarbij
enkele seconden weg. Ontbreekt `improxy` op de gateway, dan blijft de huidige
proxy in gebruik en staat dat in het logboek.

#### Het SSH-wachtwoord bewaren of niet

Een firmware-update kan ook het bestand `authorized_keys` van de gateway
verwijderen. De sleutel werkt dan niet meer, precies op het moment dat de app
nodig is. Het SSH-wachtwoord van een UniFi-gateway hoort bij de
console-instellingen en blijft na een update bestaan. Met het wachtwoord
ingevuld kan de app dus alsnog inloggen, zijn sleutel terugzetten en het
herstel uitvoeren.

Zonder wachtwoord meldt de app in die situatie `auth_failed` en moet je de
sleutel opnieuw handmatig toevoegen (stap 5 hierboven).

Je kunt het wachtwoord buiten de app-configuratie houden door het in
`secrets.yaml` te zetten en `!secret gateway_ssh_password` in te vullen.

#### Een gewijzigde hostsleutel accepteren of niet

De app onthoudt bij het eerste contact de SSH-hostsleutel van de gateway en
weigert te verbinden als die verandert. Sommige firmware-updates maken een
nieuwe hostsleutel aan. Staat `accept_changed_host_key` uit, dan meldt de app
`host_key_changed` en wacht op jou: zet de optie aan, herstart de app één keer
en zet de optie weer uit. Laat je hem aan staan, dan blijft de app ook zonder
toezicht werken, maar merkt hij een ander apparaat op hetzelfde adres niet
meer op.

### Entiteiten

De app maakt drie entiteiten aan:

| Entiteit | Betekenis |
| -------- | --------- |
| `binary_sensor.udm_iptv_watchdog_iptv` | `on` zolang udm-iptv is geïnstalleerd en draait |
| `sensor.udm_iptv_watchdog_status` | Statuscode, zie hieronder. Attributen: toelichting, laatste controle, pakketversie, IPTV-interface en -adres, IGMP-proxy, firmware van de gateway, laatste herstel, of er een configuratieback-up is |
| `sensor.udm_iptv_watchdog_last_repair` | Tijdstip van het laatste geslaagde herstel |

Statuscodes:

| Status | Betekenis |
| ------ | --------- |
| `ok` | Alles draait |
| `package_missing` | udm-iptv is niet geïnstalleerd (kenmerkend na een firmware-update) |
| `config_missing` | `/etc/udm-iptv.conf` ontbreekt |
| `service_down` | De dienst is niet actief |
| `proxy_down` | De IGMP-proxy draait niet |
| `no_address` | De IPTV-interface heeft geen IPv4-adres |
| `repairing` | Er loopt een herstel |
| `repair_failed` | Er is hersteld, maar het probleem bestaat nog |
| `no_backup` | De app heeft udm-iptv nog nooit werkend gezien en heeft dus geen configuratieback-up; hij herstelt dan niet automatisch |
| `unreachable` | De gateway reageert niet op SSH (ook tijdens een herstart of update) |
| `auth_failed` | De sleutel, en het wachtwoord als dat is ingevuld, zijn geweigerd |
| `host_key_changed` | De SSH-hostsleutel van de gateway is veranderd |
| `probe_failed` | Ingelogd, maar de controle kon niet worden uitgevoerd |

De entiteiten worden via de API van Home Assistant gezet. Ze hebben geen unieke
ID, dus je kunt ze in de interface niet hernoemen of aan een ruimte koppelen,
en na een herstart van Home Assistant verschijnen ze weer bij de eerstvolgende
controle.

#### Dashboardkaart

Een kant-en-klare kaart met alleen standaardonderdelen van Home Assistant; je
hoeft er niets extra voor te installeren. Open je dashboard, kies **Bewerken**
→ **Kaart toevoegen** → **Handmatig** en plak dit:

```yaml
type: entities
title: UDM IPTV Watchdog
show_header_toggle: false
entities:
  - entity: binary_sensor.udm_iptv_watchdog_iptv
    name: IPTV
  - entity: sensor.udm_iptv_watchdog_status
    name: Status
    icon: mdi:shield-check-outline
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: detail
    name: Toelichting
    icon: mdi:information-outline
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: last_check
    name: Laatste controle
    icon: mdi:clock-check-outline
    format: relative
  - entity: sensor.udm_iptv_watchdog_last_repair
    name: Laatste herstel
    icon: mdi:wrench-clock
  - type: section
    label: Gateway
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: igmp_proxy
    name: IGMP-proxy
    icon: mdi:swap-horizontal
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: package_version
    name: Versie udm-iptv
    icon: mdi:package-variant-closed
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: gateway_firmware
    name: Firmware
    icon: mdi:router-network
  - type: section
    label: Opdrachten
  - type: buttons
    entities:
      - entity: sensor.udm_iptv_watchdog_status
        name: Nu controleren
        icon: mdi:refresh
        tap_action:
          action: perform-action
          perform_action: hassio.app_stdin
          data:
            app: xxxxxxxx_udm_iptv_watchdog
            input: check
      - entity: sensor.udm_iptv_watchdog_status
        name: Herstellen
        icon: mdi:wrench
        tap_action:
          action: perform-action
          perform_action: hassio.app_stdin
          data:
            app: xxxxxxxx_udm_iptv_watchdog
            input: repair
          confirmation:
            text: "udm-iptv nu herstellen? De tv valt even weg."
```

De kaart staat ook als los bestand in de repository:
[card-nl.yaml](https://github.com/schmeitz/ha-udm-iptv-watchdog/blob/main/dashboard/card-nl.yaml)
(Engels: [card-en.yaml](https://github.com/schmeitz/ha-udm-iptv-watchdog/blob/main/dashboard/card-en.yaml)).

Vervang op twee plaatsen `xxxxxxxx_udm_iptv_watchdog` door de aanduiding van de
app op jouw systeem (zie [Opdrachten](#opdrachten)). De knop **Herstellen**
vraagt eerst om bevestiging. Wil je geen knoppen, haal dan alles vanaf
`- type: section` met het label Opdrachten weg.

#### Voorbeeld: melding op je telefoon

```yaml
automation:
  - alias: Tv is hersteld
    triggers:
      - trigger: state
        entity_id: sensor.udm_iptv_watchdog_last_repair
    actions:
      - action: notify.notify
        data:
          title: Tv hersteld
          message: "{{ state_attr('sensor.udm_iptv_watchdog_status', 'detail') }}"
```

### Opdrachten

Je kunt de app opdrachten sturen met de actie `hassio.app_stdin` (in oudere
versies van Home Assistant: `hassio.addon_stdin` met `addon:` in plaats van
`app:`):

```yaml
action: hassio.app_stdin
data:
  app: xxxxxxxx_udm_iptv_watchdog
  input: check
```

Vervang `xxxxxxxx_udm_iptv_watchdog` door de aanduiding van de app op jouw
systeem; dat is het laatste deel van het adres van de app-pagina in Home
Assistant.

| Opdracht | Effect |
| -------- | ------ |
| `check` | Nu controleren in plaats van wachten op het volgende interval |
| `repair` | Nu herstellen, zonder de pauze tussen pogingen; herstart de dienst als er niets mis is |
| `reinstall` | Het pakket opnieuw installeren en de bewaarde configuratie terugzetten, ook als er niets mis is |
| `backup` | De configuratieback-up nu verversen (alleen als udm-iptv werkt) |

### Veiligheid

Lees dit voordat je de app installeert.

- **De app heeft root-toegang tot je gateway.** Dat maakt het herstel mogelijk,
  en het betekent dat wie de app of zijn opslag in handen heeft, ook je router
  in handen heeft.
- De geheime SSH-sleutel wordt op je Home Assistant-server aangemaakt en blijft
  in de opslag van de app (`/data/ssh`). Hij wordt nergens naartoe gestuurd.
  Hij zit wel in de back-ups van Home Assistant, dus behandel die als
  vertrouwelijk.
- Het optionele SSH-wachtwoord staat in de app-configuratie, net als elke
  andere app-optie in Home Assistant.
- De configuratieback-up (`/data/backup/udm-iptv.conf`) bevat interfacenamen en
  adresbereiken, geen wachtwoorden.
- Bij een herinstallatie downloadt de gateway het pakket udm-iptv via HTTPS van
  de officiële GitHub-releases van dat project en installeert het als root.
  De app controleert eerst de SHA-256-controlesom: klopt die niet, dan wordt
  het pakket niet geïnstalleerd. Voor versie 3.0.6 is de controlesom
  ingebouwd; voor een andere versie vul je `udm_iptv_sha256` in, anders
  wordt het pakket zonder controle geïnstalleerd en staat dat in het logboek.
- De app herstelt pas automatisch nadat hij udm-iptv één keer werkend heeft
  gezien. Zonder die back-up blijft hij van de gateway af tot je zelf een
  opdracht geeft.
- Mislukt een herstel, dan verdubbelt de wachttijd tot de volgende poging
  (tot hooguit een dag). Een probleem dat de app niet kan oplossen leidt zo
  niet tot het telkens herstarten van je tv-dienst.
- Alles wat op de gateway wordt uitgevoerd heeft een tijdslimiet, zodat een
  hangende verbinding of download de bewaking niet stillegt.
- Accepteert de app een gewijzigde hostsleutel en wordt daarna zijn SSH-sleutel
  geweigerd, dan stuurt hij het wachtwoord niet mee. Dat is precies het beeld
  van een nagemaakte gateway. Controleer de gateway en herstart de app.
- De vingerafdruk van de hostsleutel van de gateway staat in het logboek zodra
  die nieuw of gewijzigd is. Vergelijk hem één keer met de gateway zelf:
  `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`.
- **Aanbevolen:** beperk de sleutel van de app op de gateway tot je Home
  Assistant-server. Zet in `/root/.ssh/authorized_keys` vóór de regel van de
  app: `from="<IP van Home Assistant>",restrict ` (met een spatie erna). De
  sleutel werkt dan alleen vanaf dat adres en kan geen tunnels opzetten.
- Laat het SSH-wachtwoord leeg als je het niet nodig hebt, en laat
  "Automatisch bijwerken" van de app uit: een update krijgt root-toegang tot
  je gateway, dus bekijk eerst wat er verandert.
- De app gebruikt de API van Home Assistant alleen om zijn drie entiteiten te
  zetten en meldingen te maken.

### Problemen oplossen

**`unreachable`** Controleer het adres en of SSH op de gateway aanstaat. Deze
status is normaal terwijl de gateway herstart.

**`auth_failed`** De sleutel staat niet (meer) in `authorized_keys` op de
gateway. Voeg hem opnieuw toe of vul het SSH-wachtwoord in.

**`host_key_changed`** Zie "Een gewijzigde hostsleutel accepteren of niet".

**`no_backup`** De app is geïnstalleerd toen udm-iptv al kapot was en heeft dus
nooit een werkende configuratie gezien. Voer het officiële installatiescript
van udm-iptv één keer uit op de gateway; de app maakt zijn back-up bij de
volgende controle.

**`repair_failed`** Open het logboek van de app; de uitvoer van het herstel op
de gateway staat daarin, met `[gateway]` ervoor. Op de gateway zelf laten
`udm-iptv diagnose` en `journalctl -u udm-iptv` meer zien.
De app probeert het later vanzelf opnieuw, met een steeds langere wachttijd.
Met de opdracht `repair` probeer je het meteen.

**De tv werkt niet terwijl de status `ok` is** De app controleert de gateway,
niet het beeld op je tv. Problemen in het netwerk van de aanbieder, in de
switch (IGMP-snooping) of in de decoder ziet hij niet.

### Beperkingen

- De app herstelt udm-iptv; hij vervangt of wijzigt het niet. Fouten en
  ondersteuning van apparaten horen bij het udm-iptv-project.
- Werkt het officiële installatiescript van udm-iptv niet op een bepaald model
  of een bepaalde firmware, dan werkt deze app daar ook niet.
- De IGMP-proxy `improxy` hoort bij de firmware van UniFi en is niet los te
  installeren. Ontbreekt hij, dan installeert de app `igmpproxy` uit Debian
  en zet `IPTV_IGMPPROXY_PROGRAM="igmpproxy"` in `/etc/udm-iptv.conf`. Dat
  staat dan in het logboek. Verwijder `improxy` dus niet zelf.
- De app is getest op een UCG Max, een UCG Ultra en een Dream Machine SE.
- Het herstel is getest door udm-iptv van een UCG Max (firmware 6.0.19) te
  verwijderen. Het gedrag na een echte firmware-update, en of de SSH-sleutel
  die overleeft, is nog niet bevestigd.
- Apps draaien alleen op `aarch64` en `amd64`.

### Makers en licentie

Bedacht en ontwikkeld door **ByteForge-M**
([github.com/schmeitz](https://github.com/schmeitz)), gebouwd in samenwerking
met **Claude**, de AI-assistent van Anthropic.

udm-iptv is geschreven door Fabian Mastenbroek en anderen en valt onder de
GPL-2.0-licentie. Deze app bevat udm-iptv niet, maar downloadt de officiële
release op de gateway.

Deze app valt onder de MIT-licentie. Het is een communityproject, niet
verbonden aan Ubiquiti, KPN of het udm-iptv-project.

---

## English

This app keeps IPTV working on a UniFi gateway that uses
[udm-iptv](https://github.com/fabianishere/udm-iptv) by Fabian Mastenbroek.

A UniFi OS firmware update rebuilds the system partition of the gateway. The
udm-iptv package, and sometimes its configuration, is gone afterwards and the
TV stops working until someone logs in and runs the installer again. This app
does that for you: it checks the gateway over SSH and repairs udm-iptv when it
is missing or stopped.

### What it does

Every check interval (5 minutes by default) the app logs in on the gateway and
looks at five things:

1. Is the `udm-iptv` package installed?
2. Does `/etc/udm-iptv.conf` exist?
3. Is the `udm-iptv` service active?
4. Is the IGMP proxy (`improxy` or `igmpproxy`) running?
5. Does the IPTV interface have an IPv4 address?

While everything is fine it keeps a copy of `/etc/udm-iptv.conf` in its own
storage. When something is wrong it repairs the smallest thing that fixes it:

| Problem                  | Repair                                                           |
| ------------------------ | ---------------------------------------------------------------- |
| Package missing          | Reinstall the official udm-iptv release, restore the saved configuration, start the service |
| Configuration missing    | Restore the saved configuration, restart the service             |
| Service or proxy stopped | Restart the service                                              |
| No address on the IPTV interface | Restart the service                                      |

The app is careful while doing so:

- It only repairs automatically after it has seen udm-iptv working once, so
  a backup of the configuration exists.
- When a repair fails, the wait until the next attempt doubles, up to one
  day. As soon as everything works again, the count starts over.
- After a repair it looks up to four times before reporting a failure.
- A normal check costs one SSH connection; the configuration is only fetched
  when it changed.

### Requirements

- Home Assistant OS or Home Assistant Supervised (apps are not available on
  Home Assistant Container or Core installations).
- A UniFi gateway on UniFi OS 2 or newer on which udm-iptv is **already
  installed and working**. The app restores an existing setup; it does not
  do the first installation.
- SSH enabled on the gateway (UniFi OS console settings) and the SSH password
  at hand for the one-time setup.
- The Home Assistant server must be able to reach the gateway on the SSH port.

### Installation

1. Add this repository to the app store: **Settings → Apps → App store → ⋮ →
   Repositories**, and add `https://github.com/schmeitz/ha-udm-iptv-watchdog`.
2. Install **UDM IPTV Watchdog**.
3. On the **Configuration** tab set **Gateway address** to the address of your
   gateway and save.
4. Start the app and open the **Log** tab. The app prints its public SSH key,
   one line that starts with `ssh-ed25519`.
5. Give that key access to the gateway, in one of two ways:
   - **By hand.** Log in on the gateway (`ssh root@<gateway>`) and run, with
     the full line from the log between the quotes:

     ```sh
     mkdir -p ~/.ssh && echo "ssh-ed25519 AAAA... udm-iptv-watchdog" >> ~/.ssh/authorized_keys
     ```

   - **Automatically.** Fill in **SSH password** in the configuration and
     restart the app. It logs in with the password once and installs the key
     itself.
6. Check the log. You should see `Configuration of udm-iptv backed up`, and the
   sensor `sensor.udm_iptv_watchdog_status` should read `ok`.

That first backup matters: without it the app cannot restore your setup after
a firmware update.

### Configuration

| Option | Default | Meaning |
| ------ | ------- | ------- |
| `gateway_host` | `192.168.1.1` | IP address or host name of the gateway |
| `gateway_port` | `22` | SSH port |
| `gateway_user` | `root` | SSH user |
| `gateway_password` | empty | Optional fallback when the key is refused, see below |
| `check_interval` | `300` | Seconds between checks (60 to 86400) |
| `auto_repair` | `true` | Repair automatically; when `false` the app only reports |
| `repair_cooldown` | `900` | Minimum seconds between automatic repair attempts. Every failed attempt doubles the wait, up to one day |
| `udm_iptv_version` | `3.0.6` | udm-iptv release that is installed when the package is missing |
| `udm_iptv_sha256` | empty | SHA-256 checksum of the package. Only needed for a version other than 3.0.6; the app knows the one for 3.0.6 |
| `accept_changed_host_key` | `false` | Keep working when the SSH host key of the gateway changed |
| `notifications` | `true` | Persistent notification after a repair or failure |
| `language` | `auto` | Language of notifications and status texts: `auto` follows the language of Home Assistant, or choose `nl` or `en`. The log stays English |
| `igmp_proxy` | `keep` | IGMP proxy used by udm-iptv: `keep` changes nothing, or choose `improxy` or `igmpproxy`. See below |
| `quickleave` | `keep` | Quickleave: `keep` changes nothing, `on` for faster zapping, `off` with several IPTV decoders. See below |

#### IGMP proxy and quickleave

udm-iptv forwards the IPTV traffic with an IGMP proxy. There are two:
`improxy`, which is part of the UniFi firmware and the default, and
`igmpproxy` from Debian. Both work; which one zaps best depends on your
setup.

**Quickleave** decides what happens when you zap away. When it is on, the old
channel is left at your provider right away. When it is off, the old stream
keeps coming in next to the new one for a while, which can make zapping slow
or stuttering.

- **One IPTV decoder:** set `quickleave` to `on`.
- **Several decoders:** when two decoders watch the same channel and one
  zaps away, the picture on the other can freeze briefly. If that happens,
  set `quickleave` to `off`.

Good to know: when the setting is not filled in in udm-iptv, quickleave is
off with `improxy` and on with `igmpproxy`. Switching proxies can therefore
change how zapping feels. `on` or `off` pins it down.

With `keep` (the default) the app leaves these settings alone. With any other
choice the app changes two lines in `/etc/udm-iptv.conf` on the gateway at
the next check (`IPTV_IGMPPROXY_PROGRAM` and
`IPTV_IGMPPROXY_DISABLE_QUICKLEAVE`) and restarts udm-iptv. The TV drops for
a few seconds. When `improxy` is missing on the gateway, the current proxy
stays in use and the log says so.

#### Should I store the SSH password?

A firmware update can also remove `authorized_keys` from the gateway. If that
happens the key no longer works at exactly the moment the app is needed. The
SSH password of a UniFi gateway is part of the console configuration and
survives updates, so with the password stored the app can still get in, put
its key back and do the repair.

Without the password the app reports `auth_failed` in that situation and you
have to add the key again by hand (step 5 above).

You can keep the password out of the app configuration by putting it in
`secrets.yaml` and entering `!secret gateway_ssh_password`.

#### Should I accept a changed host key?

The app remembers the SSH host key of the gateway on first contact and refuses
to connect when it changes. Some firmware updates generate a new host key.
With `accept_changed_host_key` off the app then reports `host_key_changed` and
waits for you; turn the option on, restart the app once and turn it off again.
Leaving it on means the app also keeps working unattended, at the price of no
longer noticing a different device on that address.

### Entities

The app creates three entities:

| Entity | Meaning |
| ------ | ------- |
| `binary_sensor.udm_iptv_watchdog_iptv` | `on` while udm-iptv is installed and running |
| `sensor.udm_iptv_watchdog_status` | Status code, see below. Attributes: detail text, last check, package version, IPTV interface and address, IGMP proxy, gateway firmware, last repair, whether a configuration backup exists |
| `sensor.udm_iptv_watchdog_last_repair` | Time of the last successful repair |

Status codes:

| Status | Meaning |
| ------ | ------- |
| `ok` | Everything is running |
| `package_missing` | udm-iptv is not installed (typical after a firmware update) |
| `config_missing` | `/etc/udm-iptv.conf` is missing |
| `service_down` | The service is not active |
| `proxy_down` | The IGMP proxy is not running |
| `no_address` | The IPTV interface has no IPv4 address |
| `repairing` | A repair is in progress |
| `repair_failed` | A repair was done but the problem remains |
| `no_backup` | The app has never seen udm-iptv working, so it has no configuration backup; it does not repair automatically then |
| `unreachable` | The gateway does not answer on SSH (also during a reboot or update) |
| `auth_failed` | Key, and password if set, were refused |
| `host_key_changed` | The SSH host key of the gateway changed |
| `probe_failed` | Logged in, but the check could not be run |

The entities are set through the Home Assistant API. They have no unique ID, so
they cannot be renamed or assigned to an area in the UI, and after a restart of
Home Assistant they reappear at the next check.

#### Dashboard card

A ready-made card that only uses standard Home Assistant parts; nothing extra
to install. Open your dashboard, choose **Edit** → **Add card** → **Manual**
and paste this:

```yaml
type: entities
title: UDM IPTV Watchdog
show_header_toggle: false
entities:
  - entity: binary_sensor.udm_iptv_watchdog_iptv
    name: IPTV
  - entity: sensor.udm_iptv_watchdog_status
    name: Status
    icon: mdi:shield-check-outline
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: detail
    name: Detail
    icon: mdi:information-outline
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: last_check
    name: Last check
    icon: mdi:clock-check-outline
    format: relative
  - entity: sensor.udm_iptv_watchdog_last_repair
    name: Last repair
    icon: mdi:wrench-clock
  - type: section
    label: Gateway
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: igmp_proxy
    name: IGMP-proxy
    icon: mdi:swap-horizontal
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: package_version
    name: udm-iptv version
    icon: mdi:package-variant-closed
  - type: attribute
    entity: sensor.udm_iptv_watchdog_status
    attribute: gateway_firmware
    name: Firmware
    icon: mdi:router-network
  - type: section
    label: Commands
  - type: buttons
    entities:
      - entity: sensor.udm_iptv_watchdog_status
        name: Check now
        icon: mdi:refresh
        tap_action:
          action: perform-action
          perform_action: hassio.app_stdin
          data:
            app: xxxxxxxx_udm_iptv_watchdog
            input: check
      - entity: sensor.udm_iptv_watchdog_status
        name: Repair
        icon: mdi:wrench
        tap_action:
          action: perform-action
          perform_action: hassio.app_stdin
          data:
            app: xxxxxxxx_udm_iptv_watchdog
            input: repair
          confirmation:
            text: "Repair udm-iptv now? The TV drops for a moment."
```

The card is also available as a file in the repository:
[card-en.yaml](https://github.com/schmeitz/ha-udm-iptv-watchdog/blob/main/dashboard/card-en.yaml)
(Dutch: [card-nl.yaml](https://github.com/schmeitz/ha-udm-iptv-watchdog/blob/main/dashboard/card-nl.yaml)).

Replace `xxxxxxxx_udm_iptv_watchdog` in two places with the identifier of the
app on your system (see [Commands](#commands)). The **Repair** button asks for
confirmation first. If you do not want buttons, remove everything from
`- type: section` with the label Commands.

#### Example: notification on your phone

```yaml
automation:
  - alias: IPTV was repaired
    triggers:
      - trigger: state
        entity_id: sensor.udm_iptv_watchdog_last_repair
    actions:
      - action: notify.notify
        data:
          title: IPTV repaired
          message: "{{ state_attr('sensor.udm_iptv_watchdog_status', 'detail') }}"
```

### Commands

You can send commands to the app with the action `hassio.app_stdin` (on older
Home Assistant versions: `hassio.addon_stdin` with `addon:` instead of `app:`):

```yaml
action: hassio.app_stdin
data:
  app: xxxxxxxx_udm_iptv_watchdog
  input: check
```

Replace `xxxxxxxx_udm_iptv_watchdog` with the identifier of the app on your
system; it is the last part of the address of the app page in Home Assistant.

| Command | Effect |
| ------- | ------ |
| `check` | Check now instead of waiting for the next interval |
| `repair` | Repair now, ignoring the pause between attempts; restarts the service when nothing is wrong |
| `reinstall` | Reinstall the package and restore the saved configuration, even when nothing is wrong |
| `backup` | Refresh the configuration backup now (only while udm-iptv is working) |

### Security

Read this before you install the app.

- **The app has root access to your gateway.** That is what makes the repair
  possible, and it means anyone who controls the app or its storage controls
  your router.
- The private SSH key is generated on your Home Assistant server and stays in
  the storage of the app (`/data/ssh`). It is never uploaded anywhere. It is
  included in Home Assistant backups, so treat those as sensitive.
- The optional SSH password is stored in the app configuration, like every
  other app option in Home Assistant.
- The configuration backup (`/data/backup/udm-iptv.conf`) contains interface
  names and address ranges, no passwords.
- During a reinstall the gateway downloads the udm-iptv package from the
  official GitHub releases of that project over HTTPS and installs it as root.
  The app verifies the SHA-256 checksum first: when it does not match, the
  package is not installed. The checksum for version 3.0.6 is built in; for
  another version fill in `udm_iptv_sha256`, otherwise the package is
  installed without verification and the log says so.
- The app only repairs automatically after it has seen udm-iptv working
  once. Without that backup it leaves the gateway alone until you send a
  command yourself.
- When a repair fails, the wait until the next attempt doubles (up to one
  day). A problem the app cannot fix therefore never turns into restarting
  your TV service over and over.
- Everything that runs on the gateway has a time limit, so a hanging
  connection or download cannot stall the watchdog.
- When the app accepts a changed host key and its SSH key is then refused, it
  does not send the password. That is exactly what an impostor gateway looks
  like. Check the gateway and restart the app.
- The fingerprint of the gateway's host key is written to the log when it is
  new or changed. Compare it once with the gateway itself:
  `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`.
- **Recommended:** limit the app's key on the gateway to your Home Assistant
  server. In `/root/.ssh/authorized_keys`, put this in front of the app's
  line: `from="<IP of Home Assistant>",restrict ` (followed by a space). The
  key then only works from that address and cannot set up tunnels.
- Leave the SSH password empty when you do not need it, and keep "Auto
  update" of the app off: an update gets root access to your gateway, so look
  at what changes first.
- The app uses the Home Assistant API only to set its three entities and to
  create notifications.

### Troubleshooting

**`unreachable`** Check the address and that SSH is enabled on the gateway. The
status is normal while the gateway reboots.

**`auth_failed`** The key is not (or no longer) in `authorized_keys` on the
gateway. Add it again, or set the SSH password.

**`host_key_changed`** See "Should I accept a changed host key?".

**`no_backup`** The app was installed when udm-iptv was already broken, so it
never saw a working configuration. Run the official udm-iptv installer on the
gateway once; the app takes its backup at the next check.

**`repair_failed`** Open the log of the app; the output of the repair on the
gateway is in there, prefixed with `[gateway]`. On the gateway itself
`udm-iptv diagnose` and `journalctl -u udm-iptv` show more.
The app tries again later by itself, with a growing wait. The `repair`
command tries right away.

**TV still does not work while the status is `ok`** The app checks the
gateway, not the picture on your TV. Problems in the provider network, the
switch (IGMP snooping) or the decoder are outside its view.

### Limitations

- The app restores udm-iptv; it does not replace or modify it. Bugs and device
  support belong to the udm-iptv project.
- A gateway model or firmware on which the official udm-iptv installer does not
  work will not work with this app either.
- The IGMP proxy `improxy` is part of the UniFi firmware and cannot be
  installed separately. When it is missing, the app installs `igmpproxy`
  from Debian and sets `IPTV_IGMPPROXY_PROGRAM="igmpproxy"` in
  `/etc/udm-iptv.conf`. The log says so. Do not remove `improxy` yourself.
- The app has been tested on a UCG Max, a UCG Ultra and a Dream Machine SE.
- The repair was tested by removing udm-iptv from a UCG Max (firmware
  6.0.19). The behaviour after a real firmware update, and whether the SSH
  key survives one, has not been confirmed yet.
- Apps only run on `aarch64` and `amd64`.

### Credits and license

Conceived and developed by **ByteForge-M**
([github.com/schmeitz](https://github.com/schmeitz)), built in collaboration
with **Claude**, the AI assistant by Anthropic.

udm-iptv is written by Fabian Mastenbroek and contributors and is licensed
under GPL-2.0. This app does not contain udm-iptv; it downloads the official
release on the gateway.

This app is released under the MIT license. It is a community project and is
not affiliated with Ubiquiti, KPN or the udm-iptv project.
