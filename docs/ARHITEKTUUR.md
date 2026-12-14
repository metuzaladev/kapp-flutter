# Käpp — koodi ülesehitus

See dokument selgitab, kuidas Käpa Flutteri rakendus on üles ehitatud ja miks. Rakendus teostab
Figma faili „Käpp — Dog Park App · Design System & Screens“ kõik vaated ning töötab
**näidisandmetega**: serverit pole, kõik muudatused elavad mälus kuni rakenduse sulgemiseni.

## 1. Kaustad

```
lib/
├── main.dart                käivitus: laeb tõlked, käivitab KappApp'i
├── app.dart                 MaterialApp: teema (hele/tume), keel, router
├── router.dart              kõik marsruudid ja Routes-klass teedega
├── theme/                   Figma muutujad koodina
│   ├── colors.dart          KÕIK värvid (hele ja tume palett) — ainuke koht hex-väärtustega
│   ├── text_styles.dart     Figma tekstistiilid (Manrope + DM Sans)
│   ├── spacing.dart         vahed ja nurgaraadiused
│   └── app_theme.dart       Material'i teema, mis kasutab ülaltoodut
├── l10n/                    tõlked ja vormindus
│   ├── translations.dart    JSON-tõlgete laadija, {kohatäited}, mitmuse vormid
│   ├── format.dart          km, hind, kellaaeg, kuupäev vastavalt keelele
│   └── describe.dart        korduvad kirjeldused („Cardigan corgi · 5 kuud“)
├── data/                    andmed ja olek
│   ├── models.dart          andmeklassid (Park, Dog, Visit, Booking …)
│   ├── demo_data.dart       näidisandmed Figma järgi
│   ├── app_state.dart       kogu rakenduse olek + meetodid (ChangeNotifier)
│   └── connection.dart      internetiühenduse kontroll
├── widgets/                 Figma komponendid Flutteri vidinatena
└── screens/                 vaated Figma sektsioonide kaupa
    ├── app_shell.dart       alumise menüüribaga raam nelja vahelehe ümber
    ├── account/  home/  map/  visits/  dogs/  community/  services/  profile/  rewards/
assets/
├── i18n/{et,en,ru}.json     kõik tekstid kolmes keeles, rühmitatud vaate järgi
├── icons/*.svg              Lucide ikoonid (samad mis Figmas)
├── images/photos/*.jpg      Figmast eksporditud fotod
└── fonts/                   Manrope ja DM Sans
test/                        ühik- ja vidinatestid
```

Reegel: **üks vaade = üks fail**, faili nimi vastab Figma kaadri nimele (vt tabel punktis 8).

## 2. Andmevoog

```
 DemoData ──(käivitusel)──► AppState (ChangeNotifier)
                               │  meetodid: checkIn(), toggleFavorite(), book() …
                               │  iga meetodi lõpus notifyListeners()
                               ▼
             ChangeNotifierProvider<AppState> (pakett provider, app.dart)
                               │
              ┌────────────────┼────────────────┐
              ▼                ▼                ▼
         HomeScreen        MapScreen        ProfileScreen …
   context.watch<AppState>() → loeb andmeid ja ehitab end uuesti, kui olek muutub
   context.read<AppState>()  → kutsub nupuvajutusel meetodit (ei telli muutusi)
```

* **Miks üks klass?** Rakendus on väike ja ilma serverita. Üks `AppState` on kõige lihtsam
  seletada ja testida (`test/app_state_test.dart` testib seda ilma ühegi vidinata).
* **Miks provider?** See on Flutteri meeskonna soovitatud lihtsaim olekuhaldus ja kursus nõuab
  pubspec'is deklareeritud paketti. `ChangeNotifierProvider.value` failis `app.dart` annab ühe
  `AppState`'i kõigile vaadetele; `watch` tellib muutused, `read` mitte (nupuvajutustes, et vaade
  ei ehitaks end asjata uuesti).
* Vaate enda ajutine olek (näiteks valitud filter või tekstiväli) on `StatefulWidget`'i sees,
  sest see ei puuduta teisi vaateid.

## 3. Navigeerimine (`router.dart`)

* Pakett **go_router**. Igal Figma vaatel on oma tee, näiteks `/map/park/politseiaia`.
* Teed on koondatud klassi `Routes`, nii et vaated kirjutavad `context.push(Routes.park(id))`
  ega pea teede tekste kordama.
* `ShellRoute` ümbritseb nelja vahelehte (Avaleht, Kaart, Teated, Profiil) ja kõiki nende alla
  kuuluvaid vaateid ühise alumise menüüribaga (`AppShell`). Aktiivne vaheleht tuleb tee algusest.
* Vormid ja sammud (kohalolek, broneerimine, muutmine) avanevad **täisekraanil** menüüriba peal,
  nagu Figmas.
* `redirect` hoolitseb sisselogimise eest: sisselogimata kasutaja suunatakse tervitusvaatele,
  uus kasutaja peab enne nõustuma tingimustega (`Legal / Consent`). Ruuter kontrollib seda uuesti
  ainult siis, kui sisselogimine või tingimuste kinnitus muutub (`access`). Kui ta kuulaks kogu
  olekut, saadaks iga salvestamine vormi tagasi vormile, sest `context.pop()` ja ruuteri
  uuendus tühistaksid teineteist.
* Täisekraanvaatest avatakse vahelehe vaade käsuga `context.go`, mitte `push`: go_router ei
  luba alumise menüüriba (`ShellRoute`) kesta virnas kaks korda.
* Filtrid avanevad alt avaneva lehena (`showFiltersSheet`), sest Figmas on need kaardi peal.

## 4. Kujundus: Figmast koodi

| Figma                          | Kood                                   |
|--------------------------------|----------------------------------------|
| Muutujad „Color“ + „Accent/Royal“ | `theme/colors.dart` (`KappColors.light` / `.dark`) |
| Tekstistiilid „Typography/*“   | `theme/text_styles.dart` (`KappText.title` …) |
| „Dimensions“ (space, radius)   | `theme/spacing.dart`                    |
| Button                         | `widgets/buttons.dart` → `KappButton`   |
| Icon Button                    | `KappRoundButton`                       |
| Chip, Chip / Icon, Chip Row    | `widgets/chips.dart` → `KappChip`, `ChipRow` |
| Segmented Control              | `SegmentedPills`                        |
| List Row, Info Card, Toggle Row | `widgets/cards.dart`                   |
| Park Card, Card / Nearest Park | `widgets/park_card.dart`                |
| Input                          | `widgets/inputs.dart` → `KappTextField` |
| Screen Header + taust          | `widgets/screen.dart` → `KappScreen`    |
| Bottom Navigation              | `widgets/bottom_nav.dart`               |
| Map Pin / Place, Dog, Cluster  | `widgets/map.dart`                      |
| Search Bar, Points Badge       | `widgets/badges.dart`                   |
| Feed / Place Post              | `widgets/feed_post_card.dart`           |

**Värvi muutmine:** ava `lib/theme/colors.dart` ja muuda mõlemas paletis `brand`, `accent`, `soft`
ja `tint`. Ükski muu fail ei sisalda värvikoode. Vidinad loevad aktiivse paleti `context.colors`
kaudu, seega tume režiim toimib automaatselt.

`KappScreen` on iga vaate ühine raam: käpamustriga taust, päis (tagasi-nupp, pealkiri,
alapealkiri), keritav sisu 24 px külgvahega ja 16 px vahega plokkide vahel ning soovi korral
allosas püsivad nupud. Tänu sellele on vaatefailides ainult vaate oma sisu.

## 5. Tõlked (`l10n/`)

* Tekstid on failides `assets/i18n/et.json`, `en.json`, `ru.json`, rühmitatud vaate järgi.
* Vaates: `context.t('home.greeting', {'dog': 'Freddy'})` → „Õue, Freddy?“
* Arvust sõltuv tekst: `context.plural('common.dogs', 6)` → „6 koera“. Vene keeles valitakse
  vorm `one / few / many` (1 собака, 3 собаки, 5 собак), vt `_pluralCategory`.
* Kõik keeled laaditakse enne esimest kaadrit (`Translations.preload()` failis `main.dart`), nii
  et keele vahetamine seadetes on kohene.
* Arvud ja kuupäevad: `context.format.km(1.2)` → „1,2 km“ / „1.2 km“, `time()` → „17.00“ / „17:00“.
* Kasutajate sisestatud sisu (arvustused, sõnumid, kirjeldused) on näidisandmetes eesti keeles,
  sest see on andmed, mitte kasutajaliides.
* Uue teksti lisamine: lisa võti kõigisse kolme faili. Test `translations_test.dart` kontrollib,
  et võtmed ja kohatäited klapivad ning et iga koodis kasutatud võti on olemas.

## 6. Kaart

`widgets/map.dart` → `KappMap` kasutab paketti **flutter_map** (Leafleti Flutteri versioon) ja
tasuta **OpenStreetMapi** kaarti, mis ei vaja kontot ega API võtit, ainult nurgas olevat viidet
„© OpenStreetMap contributors“.

Et kaart sobiks rakendusega, värvib `appColoredMap()` kaardipildid ümber värvimaatriksiga
(`ColorFilter.matrix`). Iga piksli heledus (0 = must, 1 = valge) määrab uue värvi: valge muutub
värviks `mapPaper`, must värviks `mapInk` ja hallid jäävad nende vahele. `mapOriginalColors`
jätab alles osa kaardi enda värvidest, et pargid oleksid rohekad ja vesi sinakas. Kõik kolm on
failis `theme/colors.dart`, eraldi heleda ja tumeda teema jaoks.

Markerid on tavalised vidinad: pargis olevate koerte fotod (`DogPin`), kohtade värvilised märgid
(`PlacePin`, mille saba tipp on täpselt koha peal, vt `placeMarker()`) ja kasutaja asukoht
(`UserDot`). Kaardivaade alustab vaatest, kus kasutaja ja lähimad kohad mahuvad otsinguriba ja
alumiste nuppude vahele (`CameraFit.coordinates`). Kaardi taust vajab internetti; kui seda pole,
näitab kaart teadet ja viib vaatesse „Offline State“.

## 7. Testid

```
flutter test
```

| Fail | Mida kontrollib |
|------|-----------------|
| `test/app_state_test.dart` | rakenduse loogika: lemmikud, kohalolek, broneering, sõnumid, blokeerimine, filtrid |
| `test/translations_test.dart` | kolm keelt on sünkroonis, mitmuse vormid, kõik koodis kasutatud võtmed on olemas |
| `test/format_test.dart` | km, hinnad, kellaajad ja kuupäevad eri keeltes |
| `test/screens_test.dart` | **kõik vaated** avanevad telefoni suuruses aknas eesti, inglise ja vene keeles ilma vigadeta ja üle serva jooksva tekstita; tume režiim; sisselogimise ja kohalolu märkimise voog |

Kontroll enne esitamist: `flutter analyze && flutter test`.

## 8. Figma vaated ja failid

| Figma sektsioon / vaade | Fail (`lib/screens/…`) | Tee |
|---|---|---|
| **01 Welcome & Account** | | |
| Welcome | `account/welcome_screen.dart` | `/welcome` |
| Onboarding / Discover, Connect | `account/onboarding_screens.dart` | `/onboarding/discover`, `/onboarding/connect` |
| Account / Sign Up | `account/sign_up_screen.dart` | `/sign-up` |
| Account / Log In | `account/log_in_screen.dart` | `/log-in` |
| Account / Reset Password | `account/reset_password_screen.dart` | `/reset-password` |
| Permissions / Location | `account/location_permission_screen.dart` | `/permissions/location` |
| **02 Discover Parks** | | |
| Home / Today | `home/home_screen.dart` | `/home` |
| Explore / Map (Map Full) | `map/map_screen.dart` | `/map` |
| Explore / Park List | `map/park_list_screen.dart` | `/map/parks` |
| Explore / Filters | `map/filters_sheet.dart` | leht kaardi peal |
| Park / Overview | `map/park_screen.dart` | `/map/park/:id` |
| Park / Current Visitors | `map/park_visitors_screen.dart` | `/map/park/:id/visitors` |
| Park / Reviews | `map/park_reviews_screen.dart` | `/map/park/:id/reviews` |
| **03 Visits & Community Care** | | |
| Visit / Check In | `visits/check_in_screen.dart` | `/check-in/:parkId` |
| Visit / Active | `visits/active_visit_screen.dart` | `/visit/active` |
| Visit / Plan | `visits/plan_visit_screen.dart` | `/plan/:parkId` |
| Visit / Planned | `visits/visit_planned_screen.dart` | `/plan-done` |
| Visits / History | `visits/visit_history_screen.dart` | `/profile/visits` |
| Visit / Add Review | `visits/add_review_screen.dart` | `/review/:parkId` |
| Park / Report Issue | `visits/report_issue_screen.dart` | `/report/:parkId` |
| **04 Dogs & Health** | | |
| Dogs / My Dogs | `dogs/my_dogs_screen.dart` | `/profile/dogs` |
| Dog / Profile | `dogs/dog_profile_screen.dart` | `/profile/dogs/:id` |
| Dog / Edit Profile | `dogs/edit_dog_screen.dart` | `/dog-edit/:id` (`new` = uus koer) |
| Dog / Health | `dogs/dog_health_screen.dart` | `/profile/dogs/:id/health` |
| Health / Add Vaccination | `dogs/add_vaccination_screen.dart` | `/health/:dogId/vaccination` |
| Health / Vet Visit | `dogs/vet_visit_screen.dart` | `/health/:dogId/vet-visit` |
| Dog / Photos | `dogs/dog_photos_screen.dart` | `/profile/dogs/:id/photos` |
| **05 Friends & Messages** | | |
| Community / Friends | `community/friends_screen.dart` | `/profile/friends` |
| Community / Friend Profile | `community/friend_profile_screen.dart` | `/profile/friends/:id` |
| Messages / Inbox | `community/inbox_screen.dart` | `/profile/messages` |
| Messages / Conversation | `community/conversation_screen.dart` | `/messages/:personId` |
| Notifications / Activity | `community/notifications_screen.dart` | `/notifications` |
| Saved / Favorite Parks | `community/favorite_parks_screen.dart` | `/profile/favorites` |
| Empty State / Meetups | `community/meetups_empty_screen.dart` | `/profile/meetups` |
| **06 Services & Contributions** | | |
| Services / Discover | `services/services_screen.dart` | `/home/services` |
| Service / Groomer | `services/service_screen.dart` | `/home/services/:id` |
| *(lisaks)* Lisa teenus | `services/add_service_screen.dart` | `/add-service` |
| Booking / Select Time | `services/booking_screen.dart` | `/book/:serviceId` |
| Booking / Confirmed | `services/booking_confirmed_screen.dart` | `/booking-confirmed/:id` |
| Bookings / My Bookings | `services/my_bookings_screen.dart` | `/profile/bookings` |
| Contribution / Add Park | `services/add_park_screen.dart` | `/add-park` |
| Offline State | `services/offline_screen.dart` | `/home/offline` |
| **07 Profile & Preferences** | | |
| Profile / Overview | `profile/profile_screen.dart` | `/profile` |
| Profile / Edit | `profile/edit_profile_screen.dart` | `/profile-edit` |
| Settings / Overview (uus) | `profile/settings_screen.dart` | `/profile/settings` |
| Settings / Privacy | `profile/privacy_screen.dart` | `/profile/settings/privacy` |
| Settings / Notifications | `profile/notification_settings_screen.dart` | `/profile/settings/notifications` |
| Settings / Location | `profile/location_settings_screen.dart` | `/profile/settings/location` |
| Support / Help | `profile/help_screen.dart` | `/profile/help` |
| **08 Community Safety** | | |
| Safety / Report or Block | `community/report_user_screen.dart` | `/safety/:personId` |
| **09 Explore & Rewards** | | |
| Explore / Map Provider | `map/place_screen.dart` | `/map/place/:id` |
| Explore / Community | `map/community_screen.dart` | `/map/community` |
| Rewards / Käpad | `rewards/rewards_screen.dart` | `/profile/rewards` |
| Marketplace / Pood | `rewards/shop_screen.dart` | `/profile/shop` |
| Explore / Suggest Place | `map/suggest_place_screen.dart` | `/suggest-place` |
| **10 Konto ja privaatsus** | | |
| Account / Delete | `account/delete_account_screen.dart` | `/account/delete` |
| Legal / Consent | `account/legal_screens.dart` | `/legal/consent` |
| Legal / Privacy (+ kasutustingimused) | `account/legal_screens.dart` | `/legal/privacy`, `/legal/terms` |

Figmas on kaardist kaks versiooni (Explore / Map ja Explore / Map Full) ning seadetest kaks
versiooni (Settings / Overview ja Settings / Overview (uus)). Rakenduses on kumbki üks vaade, mis
järgib uuemat kujundust. Seadetes on lisaks vanema kujunduse read „Asukoht“, „Abi ja tugi“ ja
„Lisa koertepark“, et kõik vaated oleksid kättesaadavad.

### Lisaks Figmale: oma teenuse lisamine

Teenuste nimekirja lõpus on „Lisa teenus, mida siin pole“. Vorm (`add_service_screen.dart`)
küsib nime, liiki (hooldus, treening, kliinik või **muu**, näiteks koerahotell), piirkonda ja
märkmeid. `AppState.addService` lisab teenuse nimekirja lõppu (`addedByUser: true`). Kuna see
pole Käpa partner, pole tal pakkumisi ega broneerimist ning poes seda ei näidata. Teenuse lehel
saab selle eemaldada.

### Lisaks Figmale: sõbrakutsed

Figmas on sõbrakutse ainult teavitusena („Uus sõbrakutse“), rakenduses töötab see lõpuni:

* `AppState.friendshipWith(id)` annab seose teise inimesega (`Friendship.none`, `requestSent`,
  `requestReceived` või `friends`) ning `sendFriendRequest`, `cancelFriendRequest`,
  `acceptFriendRequest` ja `declineFriendRequest` muudavad seda.
* Inimese profiil (`friend_profile_screen.dart`) näitab seose järgi nuppe: „Saada sõbrakutse“,
  „Tühista kutse“ või „Kinnita sõbrakutse“ / „Keeldu“. Sõbrale saab kirjutada ja teda parki kutsuda.
* „Oma kamp“ näitab saabunud kutseid nupuga „Kinnita“ ja jaotises „Leia uusi sõpru“ parkides
  kohatud koeraomanikke nupuga „Lisa“.
* Teadetes saab kutse kinnitada; kinnitatud kutse muutub teateks „Uus sõber“.
* „Praegu pargis“ nimekirjas avab koera puudutamine omaniku profiili.

Serverit pole, seega saadetud kutsele keegi ei vasta: see jääb ootele, kuni kasutaja selle
tühistab.

## 9. Teadlikud lihtsustused

* Näidisandmed: sisselogimine kontrollib ainult e-posti kuju ja parooli pikkust, fotode lisamine
  kasutab näidisfotosid, teavitused ei lähe kuhugi.
* Asukoht: rakendus ei loe telefoni GPS-i; luba ja eelistused salvestatakse olekusse.
* Tervisekirjed on ühised kõigile kasutaja koertele (näidisandmetes on üks koer).
