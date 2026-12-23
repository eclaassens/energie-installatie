# Wijzigingen: wat er per versie anders is, en wat je na het bijwerken doet

Voor de assistent die helpt bijwerken ([INSTRUCTIE.md](INSTRUCTIE.md), "Bijwerken"). Zoek de datum van de versie
die draaide (het installatiescript toont "Was: … van <datum>", of Beheer → Status → Versie vóór het bijwerken) en
loop alles **na** die datum door, van oud naar nieuw. Alleen de kolom **Doen** vraagt iets van de gebruiker; de rest
is ter informatie, noem het kort als het voor hem uitmaakt.

Nieuwste bovenaan.

| Datum | Wat is er anders | Doen |
|---|---|---|
| 2026-12-08 | Maandbedrag (op Nu): nieuwe keuze **Wanneer betaal je**: elke maand op de dag waarop het afrekenjaar begon, of rond de laatste werkdag, vooruit voor de volgende maand (zo schrijven sommige leveranciers af). Bij een dynamisch contract rekent het maandbedrag nu per dag: de dagen die nog komen met de prijzen en het verbruik van dezelfde dag een jaar eerder, zodat de winter als winter telt. | Nu → Maandbedrag: kies bij **Wanneer betaal je** hoe de leverancier afschrijft (zie het bankafschrift), **Bewaren**. |
| 2026-12-05 | Beheer: wat je vlak na **Bewaren** intypte, verdween soms weer. Opgelost. | — |
| 2026-12-05 | Oude code opgeruimd. Een bestand in de importmap (stap 8) verhuist na het inlezen altijd naar `import/verwerkt`. | — |
| 2026-12-04 | Thuisaccu (Verbruik → Accu): opbrengst en rendement tellen nu van het eerste tot het laatste moment dat de accu leeg was. Een accu die half vol uit de doos kwam, gaf eerst een rendement boven 100%. De accusimulaties (Nu, Accu) rekenen het huis **zonder** de accu die er al is. | Alleen met een thuisaccu: laat hem het rendement op Verbruik → Accu nakijken (meestal 75–90%). |
| 2026-12-04 | Na elke nieuwe versie rekent de app de berekeningen opnieuw uit. De eerste keer dat je Nu, Contract of Accu opent, duurt het daarom even. | — |
| 2026-12-02 | Accu-pagina: de duur in uren bij de eerste dag, en welk tarief er telt. | — |
| 2026-11-30 | De prijssensoren in HA (MQTT, `sensor.energiecontract_stroomprijs`) hebben per tijdslot ook de prijs in delen: `beurs`, `leverancier`, `energiebelasting`, `btw`. | — (alleen van belang voor wie in HA een accu op prijs laat laden; zie INSTRUCTIE.md stap 7.5) |
| 2026-11-29 | Accu en Nu rekenen een dynamisch contract door met een contract dat de app al kent: je eigen dynamische tariefperiode of een vastgelegd dynamisch aanbod. Losse opslagen intypen kan niet meer. | — |
| 2026-11-28 | **Panelen afschakelen als teruglevering geld kost** en **Slimme accu mag van het net laden** staan nu in Beheer → Instellingen, niet meer in de browser. Wat in de browser stond, neemt de app niet over. | Beheer → Instellingen: beide vinkjes nakijken, **Bewaren**. |
| 2026-11-23 | Tarieven: **Contractkorting tot en met** (de laatste dag van een welkomstkorting). | Beheer → Tarieven: bij de huidige periode (**Bekijken**) de einddatum van de korting invullen als die maar een jaar geldt. |
| 2026-11-23 | Sensoren: optioneel het laadvermogen van de auto (uit het net / uit zon), voor Accu → Dag → Terugspelen. | Optioneel: Beheer → Sensoren (INSTRUCTIE.md stap 2, "Auto"). |
| 2026-11-22 | Eén keuze **Reken met marktprijzen** voor de hele app (op Nu, Contract en Accu). | — |
| 2026-11-20 | Een aanbod van gaslicht.com vastleggen zonder assistent: bladwijzerknop of plakvak bij **Contract → Aanbod vastleggen**. | Optioneel: de bladwijzerknop installeren (INSTRUCTIE.md stap 7.4). |
| 2026-11-19 | Een aangekondigde prijswijziging voer je meteen in als nieuwe periode met de datum van de wijziging; tot die dag rekent de app met het tarief van vandaag. | — |
| 2026-11-17 | Dynamisch contract met de werkelijke prijzen van de leverancier (enever.nl). Nodig: `ENEVER_TOKEN` in `.env`. | Alleen bij een dynamisch contract: token maken (stap 5), script opnieuw draaien met **j**, `ENEVER_TOKEN=` invullen; dan Beheer → Tarieven → de dynamische periode → leverancier kiezen. |
| 2026-11-17 | MQTT: de prijs per uur naar HA (`sensor.energiecontract_stroomprijs`, `_terugleverprijs`). `binary_sensor.energiecontract_goedkoop_uur` en de instelling Goedkope uren zijn **opgeheven**; de app haalt de sensor bij het opstarten uit HA. | Gebruikt een automatisering in HA die binary_sensor nog: ombouwen naar de prijssensor (stap 7.5). Zoek in HA op `goedkoop_uur`. |
| 2026-11-17 | Sensoren: geen beginwaarden meer en geen aparte oude binnensensor; Buienradar kan de buitentemperatuur zijn; **een sensor vervangen** neemt de geschiedenis mee; een verdwenen sensor geeft een oranje melding. | Beheer → Sensoren: staat er "(niet in HA)" achter een sensor, kies de goede (stap 7.8). |
| 2026-11-16 | Sensoren, zonnepanelen (kWp) en gascorrectie kies je in **Beheer**, niet meer in `.env`. Oude regels (`SENSOR_…`, `PV_KWP`, `GAS_CORRECTIE`) in `.env` blijven werken; Beheer gaat voor. | Beheer → Sensoren en Instellingen nakijken. De oude regels in `.env` mogen blijven staan. |
| 2026-11-15 | De app meldt zelf een nieuwe versie (bovenin, en Beheer → Status → Versie). | Een installatie van vóór 16-11-2026 kent die melding nog niet: één keer met de hand bijwerken. |
| 2026-11-14 | Oudere verbruikshistorie importeren (stap 8). | Optioneel. |
| 2026-11-13 | Eerste versie van het installatiepakket; MQTT-login en thuisaccu-sensoren. | — |

## Voor de beheerder van deze repo

Elke wijziging in de app die de gebruiker merkt, of die iets van hem vraagt (een nieuwe instelling, iets in `.env`,
een sensor in HA die verdwijnt of anders heet), krijgt hier een regel, op de dag dat de image met die wijziging uitrolt.
Pas dan ook [INSTRUCTIE.md](INSTRUCTIE.md) aan waar het een stap raakt.
