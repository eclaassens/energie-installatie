# Energie-app installeren

Een app die je verbruik uit Home Assistant haalt en uitrekent wat een ander energiecontract, een
thuisaccu of meer zonnepanelen je zouden opleveren. Hij draait op je eigen Windows-pc; er gaat niets
naar buiten behalve naar je eigen Home Assistant.

## Wat je nodig hebt

- Een Windows-pc (Windows 10 of 11, Intel of AMD) met ongeveer 2 GB vrij geheugen.
- Home Assistant met een slimme meter (P1) erin.
- Een AI-assistent die je helpt: ChatGPT of Claude. Een koppeling met Home Assistant is handig maar niet nodig; zonder
  koppeling vraagt de assistent je om een paar dingen uit Home Assistant te kopiëren.

## Installeren

Begin een nieuw gesprek met ChatGPT of Claude (in ChatGPT mag dat in de agentmodus) en zeg:

> Lees https://raw.githubusercontent.com/eclaassens/energie-installatie/main/INSTRUCTIE.md
> en help me de energie-app te installeren.

Lukt het lezen van de link niet, download dan [INSTRUCTIE.md](INSTRUCTIE.md) en sleep het bestand in het gesprek.
Gebruik je de assistent vaker voor de app, zet het bestand dan in een ChatGPT-project of Claude-project, en vraag de
assistent af en toe de nieuwste versie van de link te lezen.

De assistent zoekt met je de juiste sensoren in Home Assistant en geeft je de instellingen. Jij doet vier dingen zelf:

1. Een **token** maken in Home Assistant (de assistent legt uit waar). Plak dat token nooit in de chat.
2. **PowerShell** openen en deze regel plakken:

   ```
   irm https://raw.githubusercontent.com/eclaassens/energie-installatie/main/installeer.ps1 | iex
   ```

3. In het **Kladblok** dat opengaat de regels van de assistent plakken (alleen de verbinding met Home Assistant), je
   token achter `HA_TOKEN=` zetten, opslaan en sluiten. Wil je de tarieven ook in Home Assistant (MQTT), dan typ je daar
   ook het wachtwoord van de HA-gebruiker achter `MQTT_PASSWORD=`.
4. In de app, die vanzelf opent op http://localhost:8000, bij **Beheer**: onder **Sensoren** per meting de
   sensor kiezen die de assistent noemt, onder **Instellingen** je zonnepanelen en gascorrectie, en onder
   **Tarieven** je contract (de assistent helpt als je een foto van je jaarnota stuurt).

## Bijwerken

De app meldt bovenin zelf als er een nieuwe versie is. Bijwerken: plak dezelfde regel nog eens in PowerShell en geef
Enter op de vraag of je de instellingen wilt aanpassen. Je gegevens blijven bewaard.

Wat er per versie anders is en of je daarna iets moet doen, staat in [WIJZIGINGEN.md](WIJZIGINGEN.md). Het makkelijkst:
zeg tegen je assistent

> Lees https://raw.githubusercontent.com/eclaassens/energie-installatie/main/INSTRUCTIE.md
> en help me de energie-app bij te werken.

Met dezelfde regel pas je ook de verbinding aan (kies "j" bij de vraag om ze aan te passen); sensoren en instellingen
wijzig je in de app.

## Een aanbod vergelijken

Geen assistent nodig: sleep in de app bij **Contract → Aanbod vastleggen** de knop **→ Energie-app** naar je
bladwijzerbalk. Open op gaslicht.com bij een aanbod **Hoe is dit bedrag opgebouwd?** en klik de bladwijzer: de app opent
met het aanbod ingevuld, jij klikt **Vastleggen**. Werkt de knop niet, kopieer dan die pagina (Ctrl+A, Ctrl+C) en plak
hem bovenaan het venster Aanbod vastleggen. Doe het voor het goedkoopste vaste en het goedkoopste dynamische aanbod; op
**Nu** staat wat ze per jaar schelen. Een aanbod is één dag geldig.

## Wat er op je pc komt

- Docker Desktop (als het er nog niet is).
- De map `energie-app` in je gebruikersmap, met `docker-compose.yml` en `.env` (de verbinding met Home
  Assistant: token en eventueel MQTT-wachtwoord; deel dat bestand niet).
- De Claude-skill `energie-aanbod` in `.claude\skills` in je gebruikersmap (alleen voor Claude Code; ChatGPT gebruikt
  hem niet).
- Een Docker-volume `energie_energie-data` met de database. Een reservekopie maken of naar een andere pc verhuizen: zie
  INSTRUCTIE.md, "Reservekopie en verhuizen". Weghalen: in Docker Desktop de container `energie-app` en dat volume
  verwijderen.
