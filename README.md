# Käpp (Flutter)

Koerapargi ja koerahoolduse äpp (TalTech ICD0018). Rakendus teostab Figma faili
„Käpp — Dog Park App · Design System & Screens“ kõik vaated ning töötab näidisandmetega:
serverit ei ole vaja.

* 60 Figma vaadet, igaüks oma failis kaustas `lib/screens/`
* kolm keelt: eesti, inglise, vene (seadetes saab vahetada)
* hele ja tume välimus
* päris kaart (OpenStreetMap, rakenduse värvides), pargid, koerad, külastused, sõbrad ja
  sõbrakutsed, sõnumid, teenused ja broneeringud, käpad ja pood

## Käivitamine

```
flutter pub get
flutter run
```

Kaardi taust vajab internetti, ülejäänud rakendus töötab ka ilma.

## Kontroll

```
flutter analyze
flutter test
```

`test/screens_test.dart` avab iga vaate telefoni suuruses aknas kõigis kolmes keeles ja kontrollib,
et midagi ei jookseks üle serva ega jääks tõlkimata.

## Ülesehitus

Lühidalt: `theme/` (Figma värvid, tekstid, vahed), `widgets/` (Figma komponendid), `screens/`
(vaated), `data/` (mudelid, näidisandmed ja olek), `l10n/` (tõlked ja vormindus), `router.dart`
(kõik teed). Täpsem selgitus, andmevoog ja Figma vaadete tabel on failis
[docs/ARHITEKTUUR.md](docs/ARHITEKTUUR.md).

Värvide muutmiseks piisab failist `lib/theme/colors.dart`.
