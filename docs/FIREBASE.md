# Firebase'i plaan (Auth + Firestore)

Selles failis on kirjas, kuidas Käpp liigub mälus olevatelt näidisandmetelt (`lib/data/demo_data.dart`)
Firebase'i peale. Nii täidab äpp ICD0018 lõputöö nõuded „päris sisselogimine“ ja „kaugandmeallikas“.
Plaan on kirjutatud enne koodi, et iga otsust saaks kaitsmisel põhjendada.

## 1. Mis muutub ja mis jääb

| Kiht | Praegu | Pärast |
|---|---|---|
| `lib/screens/`, `lib/widgets/` | vaated | jäävad samaks, lisanduvad laadimise, vea ja tühja nimekirja olekud |
| `lib/data/app_state.dart` | kõik andmed mälus | jääb `ChangeNotifier`'iks (provider), aga andmed tulevad repositooriumitest |
| `lib/data/` uued failid | – | `auth_repository.dart`, `catalogue_repository.dart`, `user_repository.dart`, `presence_repository.dart`, `weather_api.dart` |
| `lib/data/demo_data.dart` | andmete allikas | jääb ainult testidele ja Firestore'i algandmete laadimisele (`tool/seed.dart`) |

Kihid: **vaade → AppState (provider) → repository → Firebase / REST**. Vaade ei kutsu kunagi Firebase'i otse.
Iga repository meetod püüab vead kinni ja annab edasi arusaadava vea (`DataException`, mille küljes on
tõlkevõti). AppState hoiab iga laadimise kohta olekut `loading` / `error` / `ready`, nii et vaade saab
näidata laadimisindikaatorit, veateadet koos nupuga „Proovi uuesti“ või tühja nimekirja teadet.

## 2. Autentimine (Firebase Authentication)

* Registreerimine: `createUserWithEmailAndPassword`, siis luuakse dokument `users/{uid}` (nimi, keel).
* Sisselogimine: `signInWithEmailAndPassword`.
* Vead, mis näidatakse vormi all (tõlgitud et/en/ru):
  `wrong-password` / `invalid-credential` → „Vale e-post või parool“, `email-already-in-use` →
  „Selle e-postiga konto on juba olemas“, `network-request-failed` → „Võrguühendus puudub“,
  `weak-password`, `invalid-email`, `too-many-requests`.
* Enne saatmist kontrollitakse vormi: tühjad väljad, e-posti kuju, parool vähemalt 8 märki.
* Väljalogimine: `signOut()` seadete vaates.
* Sisselogimine jääb meelde: Firebase Auth salvestab sessiooni ise. Käivitusel kuulab AppState
  `authStateChanges()` voogu ja ruuter suunab kas avalehele või tervitusvaatesse.
* Parooli taastamine: `sendPasswordResetEmail`.
* „Sign in with Apple“ jääb keelatuks (vajab tasulist Apple'i arendajakontot).
* qa-lab'i jaoks märgitakse väljad: e-post `keyboardType: emailAddress` + `autofillHints: [email]`,
  parool `obscureText: true` + `autofillHints: [password]` (nii sisselogimise kui registreerimise vaates).

## 3. Firestore'i andmed

### Kataloog (kõigile sisseloginud kasutajatele lugemiseks, kirjutada ei saa)

| Kogu | Väljad (lühidalt) |
|---|---|
| `parks/{parkId}` | name, district, location (GeoPoint), amenities[], size, fenced, photo, rating, ratingCount |
| `parks/{parkId}/reviews/{reviewId}` | uid, authorName, rating, text, createdAt (kirjutab arvustuse autor) |
| `parks/{parkId}/presence/{uid}` | dogName, dogPhoto, since — **reaalajas**: kes on praegu pargis |
| `places/{placeId}` | name, category, location, address, photo, partner |
| `services/{serviceId}` | name, kind, district, offers[] (nimi, hind, kestus), discountPercent |
| `shops/{shopId}` | name, kind, items[] (nimi, hind käppades, kupong), colorIndex |
| `feed/{postId}` | placeId, authorName, action, text, photo, likes, createdAt |
| `challenges/{id}` | nameKey, goal, reward |

### Kasutaja andmed (`users/{uid}`, loeb ja kirjutab ainult kasutaja ise)

| Kogu | Sisu | Loomine / muutmine äpis |
|---|---|---|
| `users/{uid}` | name, bio, region, radiusKm, interests[], language, points, favoriteParkIds[] | profiili muutmine, lemmikud, käpad |
| `users/{uid}/dogs/{dogId}` | name, breed, sex, born, size, traits[], bio, photo | koera lisamine ja muutmine |
| `users/{uid}/dogs/{dogId}/vaccinations`, `/vetVisits` | nimi, kuupäevad, märkmed | tervise vaated |
| `users/{uid}/visits/{visitId}` | parkId, start, end, status, mood, rating | check-in, planeerimine, hinnang |
| `users/{uid}/bookings/{bookingId}` | serviceId, offer, time, status | broneerimine, tühistamine |
| `users/{uid}/pawHistory/{id}` | reason, points, time | iga tegevus, mis käppasid annab |
| `users/{uid}/redemptions/{id}` | shopId, item, code, time | kupongi vahetamine käppade vastu |
| `users/{uid}/reports/{id}` | kind, about, text, sentAt | probleemi ja kasutaja teatamine, koha soovitus |

Sõbrad ja sõnumid jäävad esialgu näidisandmeteks (nõuetele pole vaja). Neid nuppe, mis vajaksid teist
päris kasutajat, ei jäeta surnuks: need töötavad näidisinimestega ja salvestuvad kasutaja alla.

## 4. Turvareeglid (`firestore.rules`)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    function signedIn() { return request.auth != null; }
    function isOwner(uid) { return signedIn() && request.auth.uid == uid; }

    // Kataloog: loevad kõik sisseloginud kasutajad, kirjutab ainult seed-skript (Admin SDK).
    match /{collection}/{id} {
      allow read: if signedIn() && collection in ['parks', 'places', 'services', 'shops', 'feed', 'challenges'];
    }
    // Arvustus: igaüks loeb, kirjutab ainult enda nimel.
    match /parks/{parkId}/reviews/{reviewId} {
      allow read: if signedIn();
      allow create: if signedIn() && request.resource.data.uid == request.auth.uid;
    }
    // Kohalolek pargis: igaüks näeb, iga kasutaja muudab ainult oma dokumenti.
    match /parks/{parkId}/presence/{uid} {
      allow read: if signedIn();
      allow write: if isOwner(uid);
    }
    // Kasutaja enda andmed ja kõik alamkogud.
    match /users/{uid}/{document=**} {
      allow read, write: if isOwner(uid);
    }
  }
}
```

## 5. Algandmed ja õpetaja testkonto

* `tool/seed.dart` (või `tool/seed.js` Admin SDK-ga) loeb samad andmed, mis on praegu `demo_data.dart`-is,
  ja kirjutab need kogudesse `parks`, `places`, `services`, `shops`, `feed`, `challenges`.
* Testkonto luuakse käsitsi Firebase'i konsoolis (Authentication → Add user), ilma e-posti kinnituseta.
  Seed-skript täidab selle konto `users/{uid}` andmed: Freddy ja teised koerad, külastused, broneeringud,
  käpad ja kupongid. Nii näeb õpetaja ja qa-lab kohe täis äppi.
* `login_credentials.yaml` repo juurkaustas (kursuse juhendi vorming):
  ```
  # qa-lab test account
  email: <testkonto e-post>
  password: <parool ilma #-märgita>
  ```
* Tervitusvaate nupp „Proovi demot (õpetajale)“ logib sisse sama testkontoga (mitte enam mälus olevate
  andmetega).
* NB: qa-lab vajutab lõpuks ka „Kustuta konto“. Enne iga uut eelkontrolli tuleb vaadata, et testkonto
  on alles (või teha kustutamine testkontol võimatuks).

## 6. Lisafunktsioonid (vaja vähemalt 3, plaanis 4)

1. **Firebase Authentication** – punkt 2.
2. **Reaalajas andmed** – Firestore'i `snapshots()` voog: pargis praegu olevad koerad
   (`parks/{id}/presence`) uuenevad avalehel ja pargi lehel ilma värskendamata. Check-in kirjutab sinna
   dokumendi, väljaregistreerimine kustutab selle. Kaitsmisel näitab seda kahe seadmega.
3. **GPS-asukoht** – pakett `geolocator`: kaardil on kasutaja päris asukoht ja „Leia mind“ nupp,
   pargid sorditakse päris kauguse järgi. Kui luba ei anta, kasutatakse seadetes valitud piirkonda.
4. **Väline REST API** – Open-Meteo (võtit ei vaja): pargi lehel on praegune ilm ja temperatuur.
   JSON loetakse mudelklassi `Weather.fromJson`. Laadimise, vea ja võrguühenduseta oleku jaoks on oma vaade.

Varuks, kui aega jääb: koera foto kaamerast või galeriist (`image_picker`), offline-vahemälu
(Firestore'i enda offline persistence on Androidis vaikimisi sees).

## 7. Esitamine (kursuse Testlab'i juhend)

* qa-lab ehitab käsuga `flutter build apk --debug`. Selleks on vaja Android SDK-d.
* Eelkontroll käivitub **TalTechi GitLabist**: repo peab olema GitLabis (GitHubis olev PR ei piisa), seal tuleb
  sisse lülitada Instance Runners, lisada kasutaja `@testlab` õigusega Maintainer ja lisada `.gitlab-ci.yml`
  töö `qalabPreCheck` (juhendis olev curl-käsk, `platform=flutter`, `reportType=qalab`).
* Sisselogimise nupp peab olema päris nupp nähtava tekstiga ja vale sisselogimine peab näitama veateadet.
* Tutvustuse slaididel peab olema nähtav „Jäta vahele“ või „Edasi“.

## 8. Järjekord (iga samm oma commit)

1. `flutterfire configure` → `firebase_options.dart`, paketid `firebase_core`, `firebase_auth`, `cloud_firestore`.
2. AuthRepository + sisselogimine, registreerimine, väljalogimine, vead, meelde jäämine; testid.
3. Firestore'i reeglid ja seed-skript; testkonto ja `login_credentials.yaml`.
4. Kataloog Firestore'ist (pargid, kohad, teenused, poed) koos laadimise, vea ja tühja olekuga.
5. Kasutaja andmed: koerad, külastused, arvustused, broneeringud, käpad, kupongid, raportid.
6. Reaalajas kohalolek pargis.
7. GPS-asukoht.
8. Open-Meteo ilm.
9. README: Firebase'i seadistus, testkonto, Androidi ehitamine; `.gitlab-ci.yml`.
