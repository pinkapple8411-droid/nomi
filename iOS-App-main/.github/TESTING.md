# Test Documentatie

## GitHub Actions Workflow

De GitHub Actions workflow in dit project automatiseert de volgende taken:

1. **Bouwen van het project** - Zorgt ervoor dat de code succesvol kan worden gecompileerd
2. **Uitvoeren van SwiftLint** - Voert statische code-analyse uit om codekwaliteit te waarborgen
3. **Testvoorbereiding** - Zet alles klaar wat nodig is voor het testen

De workflow wordt automatisch uitgevoerd bij:
- Elke push naar de `main` branch
- Elke pull request gericht op de `main` branch

## Huidige Workflow Status

De huidige workflow richt zich op het bouwen van het project en codekwaliteit met SwiftLint. De teststap is uitgeschakeld omdat er nog geen testtargets aan het project zijn toegevoegd.

## Hoe Tests Toe te Voegen

Om geautomatiseerd testen in dit project mogelijk te maken:

1. Voeg testtargets toe aan je Xcode project:
   - Ga in Xcode naar Bestand → Nieuw → Target
   - Selecteer "Unit Testing Bundle" of "UI Testing Bundle"
   - Configureer en voeg de target toe

2. Schrijf testcases:
   - Gebruik het XCTest framework voor unit tests
   - Gebruik het XCUITest framework voor UI tests

3. Schakel de testuitvoering in de workflow in:
   - Haal de comments weg bij de teststap in `.github/workflows/ios-test.yml`

## Best Practices voor Testen

- **Unit Tests**: Test individuele componenten in isolatie
  - Focus op modellogica, controllers en hulpfuncties
  - Streef naar hoge codedekking in kritieke componenten

- **UI Tests**: Test de gebruikersinterface en app-flow
  - Focus op kritieke gebruikerstrajecten
  - Houd UI-tests gericht en onafhankelijk

- **Testorganisatie**:
  - Groepeer gerelateerde tests in testklassen
  - Gebruik beschrijvende testmethodenamen

## Tests Lokaal Uitvoeren

Om tests lokaal uit te voeren voordat je commit:

1. Open het project in Xcode
2. Selecteer de testtarget
3. Kies Product → Test (⌘U)

## Probleemoplossing

Als je problemen ondervindt met de GitHub Actions workflow:

- Controleer de buildlogs in het GitHub Actions tabblad
- Zorg ervoor dat alle dependencies correct zijn gespecificeerd in de Podfile
- Verifieer dat je project lokaal succesvol bouwt
- Zorg ervoor dat testtargets correct zijn geconfigureerd 