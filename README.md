# Frizeraj

<img src="packages/ui/assets/branding/logo.png" width="96" alt="Frizeraj logo">

Sistem za red čekanja u frizerskim salonima, bez zakazivanja termina. Klijenti preko mobilne aplikacije pregledaju salone, biraju uslugu i prijavljuju se u red. Osoblje prati prijave, upravlja dostupnošću frizera i beleži početak i završetak usluge.

Projekat iz predmeta Razvoj multiplatformskih aplikacija, tim 25.

## Tim

| Ime i prezime | Broj indeksa | GitHub nalog |
| --- | --- | --- |
| Boris Bošković | SI 114/24 | [@CoolGitGuy](https://github.com/CoolGitGuy) |
| Filip Karadžić | SI 131/24 | [@StaticVoid-0](https://github.com/StaticVoid-0) |

## Zahtevi za temu

Glavni pojam sistema je **prijava u red** za određeni salon i uslugu.

1. **Uloge.** Klijent pregleda salone, prijavljuje se u red i otkazuje svoju prijavu dok čeka. Osoblje upravlja dostupnošću frizera, početkom i završetkom usluge i nedolaskom klijenata.
2. **Stanja.** Prijava može biti na čekanju, pozvana, u toku, završena, otkazana ili označena kao nedolazak. Zajednički domen određuje dozvoljene prelaze između stanja.
3. **Pravila.** Klijent može imati najviše jednu aktivnu prijavu po salonu, prijavljivanje je dozvoljeno tokom radnog vremena, a napomena ima najviše 120 znakova. Automatska dodela bira najranijeg klijenta čiju uslugu slobodan frizer pruža. Server proverava pravila i dodelu uz aktuelne podatke iz baze.
4. **Rad bez mreže.** Android prikazuje poslednje podatke o sopstvenim prijavama i čuva otkazivanje dok se veza ne vrati. Server proverava aktuelno stanje prijave i vraća razlog kada je otkazivanje odbijeno.
5. **Posao za osoblje.** Backoffice prikazuje prijave, statuse, detalje i dostupnost frizera na većem ekranu. Osoblje koristi tastaturu i akcije za obradu reda, dok uži prozor prikazuje listu uz očuvan izbor prijave.
6. **Javni sadržaj.** U KT4 planiran je javni veb sa salonima, uslugama, cenama, radnim vremenom i stanjem reda bez ličnih podataka klijenata. Taj sadržaj dostupan je i bez naloga i ima smisla za indeksiranje u pretraživačima.

## Delovi sistema

| Deo | Korisnici | Tehnologija | Platforme |
| --- | --- | --- | --- |
| Mobilna aplikacija | klijenti | Flutter | Android |
| Backoffice | osoblje salona | Flutter | Windows, veb |
| Server | oba klijenta | Dart, Relic 1.2.0, PostgreSQL | Docker |
| Domenski paket | oba klijenta | Dart | nezavisan od platforme |

Oba klijenta koriste isti domenski paket, Bloc i mrežni adapter. Server koristi isti domen i čuva podatke u PostgreSQL-u.

## Pokretanje

Provereno sa Flutter 3.47.7 i Dart 3.13.5. Za Android su potrebni Android SDK i emulator ili povezan uređaj; za Windows Visual Studio sa opcijom **Desktop development with C++**, a za veb Chrome ili Edge.

Sve aplikacije i paketi pripadaju jednom pub workspace-u. Zavisnosti se preuzimaju iz korena projekta:

```powershell
flutter pub get
flutter devices
```

Uključi Docker Desktop. Iz korena projekta kopiraj razvojna podešavanja i podigni server i bazu:

```powershell
Copy-Item .env.example .env
docker compose up --build --wait
```

Server je na portu 8080. Prvo podizanje učitava šemu i demo podatke. Sledeće podizanje čuva stanje. `.env` je lokalni fajl. Ima razvojne vrednosti koje se koriste samo za demonstraciju.

Mobilna aplikacija, iz korena projekta, uz pokrenut Android emulator ili povezan telefon:

```powershell
cd apps/mobile
flutter run -d emulator-5554
```

Backoffice za Windows, iz zasebnog terminala u korenu projekta:

```powershell
cd apps/backoffice
flutter run -d windows
```

Za veb, iz foldera `apps/backoffice`:

```powershell
flutter run -d chrome --web-hostname localhost --web-port 7357
```

ID Android uređaja prikazuje komanda `flutter devices`. Android emulator se povezuje na `10.0.2.2:8080`, a Windows i veb koriste `localhost:8080`. Dodatnu adresu postavi pomoću `--dart-define=API_BASE_URL=https://adresa-servera`. Windows i web backend se proveravaju nad istom bazom kao mobilna aplikacija.

| Korisničko ime | Lozinka iz .env.example | Aplikacija |
| --- | --- | --- |
| `boris` | `FrizerajDemo26` | mobilna |
| `filip` | `FrizerajDemo26` | mobilna |
| `osoblje` | `FrizerajDemo26` | backoffice |

Početni skup ima 17 prijava kroz svih šest stanja. Podrazumevani demonstracioni poslovni sat je **21.11.2026. u 12:00** po vremenu Beograda. Brisanjem vrednosti `DEMO_BUSINESS_TIME` koristi se stvarno vreme. Sesija koristi stvarno vreme, pa se istek na odbrani može pokazati kratkom vrednošću `SESSION_SECONDS`, ponovnim podizanjem servera i novom prijavom.

Izričiti KT1 režim pokreće se sa `--dart-define=FRIZERAJ_FAKE=true`. U tom režimu rade početni podaci u memoriji i meni **Demo kontrole**.

## Struktura

```text
apps/mobile          mobilni klijent: saloni, forma, moje prijave i detalj
apps/backoffice      osoblje: tabela/lista, detalj i dostupnost frizera
apps/server          rute, autentifikacija, SQL migracije i upis reda
packages/domain      modeli, ID tipovi, stanja, pravila i port repozitorijuma
packages/use_cases   memorijski adapter, početni podaci i demo sat
packages/blocs       zajednički QueueBloc, događaji i stanje
packages/ui          tema, ikonice, poruke, splash i zajednički widgeti
packages/api_contract zahtevi, odgovori i kodovi grešaka
packages/api_mapping  prevod između API ugovora i domena
packages/api_client   HTTP klijent i udaljeni repozitorijumi
plugins/frizeraj_location Android lokacija preko Pigeon ugovora
```

Paketi `domain`, `use_cases` i `blocs` su čisti Dart, bez Flutter i platformskih zavisnosti. `blocs` i `use_cases` zavise od domena; aplikacije povezuju repozitorijume, Bloc i interfejs. Ekrani šalju događaje, a validacija i dozvoljene promene stanja nalaze se u domenu.

## Provere

Iz korena projekta:

```powershell
flutter analyze
flutter test packages/domain/test packages/use_cases/test packages/blocs/test packages/ui/test apps/mobile/test apps/backoffice/test tools/kt1_acceptance_test.dart
flutter test tools/kt2_acceptance_test.dart
```

Za KT2 testove sa stvarnom bazom koristi poseban Compose projekat i sveže početne podatke. Test menja stanje te baze.

```powershell
$env:API_PORT = '18080'
docker compose -p frizeraj-kt2-test up --build --wait
$env:FRIZERAJ_TEST_URL = 'http://localhost:18080'
flutter test tools/kt2_acceptance_test.dart
docker compose -p frizeraj-kt2-test down
Remove-Item Env:API_PORT, Env:FRIZERAJ_TEST_URL
```

Za novi testni prolaz koristi drugo ime Compose projekta da dobiješ praznu bazu. Testovi pokrivaju istovremenu prijavu, dodelu frizera, zastarelu reviziju, prava, vidljivost promena, API paginaciju, ugovor grešaka i web sesije.

Za proveru prijave, obnove sesije i odjave u pokrenutoj aplikaciji koristi sledeće komande u odgovarajućim folderima, dok server radi:

```powershell
# U apps/mobile
flutter test integration_test/kt2_session_test.dart -d emulator-5554

# U apps/backoffice
flutter test integration_test/kt2_session_test.dart -d windows
```

## KT3 — rad bez mreže

### Izbor klijenta i podaci

Rad bez mreže je na Androidu jer klijent nosi telefon dok čeka i može na nekoliko minuta izgubiti signal na putu do salona. Tada i dalje treba da vidi svoju prijavu, uslugu i poslednju poznatu poziciju, a ako odustane, treba da može da zabeleži otkazivanje. Istu prijavu mogu da promene najmanje dva uređaja, klijentov telefon i računar osoblja. Backoffice ostaje vezan za server jer osoblje deli isti red, a dodela sledećeg klijenta zavisi od aktuelne dostupnosti frizera i prijava sa drugih uređaja. Web backoffice pri neuspešnom povezivanju prikazuje „Nema veze sa serverom. Proveri vezu i pokušaj ponovo.”

„Moj red” i detalj prijave posmatraju SQLite preko Drift toka. Za svaki nalog i adresu servera čuva se poslednji potvrđeni snimak sopstvenih prijava, sa položajima u redu i podacima o salonima, uslugama i frizerima potrebnim za prikaz. Ekrani prikazuju vreme poslednjeg uspešnog osvežavanja i stanje veze. Dok lokalno sačuvana prijava važi, isti nalog može da otvori poslednje podatke i posle ponovnog pokretanja bez veze. Lista salona, nova prijava i akcije osoblja traže vezu sa serverom da bi korisnik radio sa aktuelnim stanjem reda.

Odjava, uključujući odjavu bez mreže, vraća na ekran za prijavu i briše lokalnu sesiju, snimak reda i istoriju odbijenih zahteva. Posle odjave bez mreže ekran za prijavu potvrđuje odjavu i objašnjava da se neposlata otkazivanja čuvaju do ponovne prijave na isti nalog uz dostupnu vezu. Istek sesije takođe čisti lokalne podatke prikaza. Zahtevi koji čekaju slanje ostaju vezani za prvobitni nalog i server, a drugi nalog ima svoj snimak i svoj red slanja.

### Slanje otkazivanja i sukob

Zahtev dobija `Idempotency-Key` pri upisu u SQLite i prikazuje se uz oznaku „Otkazivanje čeka slanje”. Dok je aplikacija aktivna, pokušaj se pokreće automatski pri učitavanju i kroz periodičnu proveru reda. Posle prekida veze, isteka vremena odgovora, HTTP 408, 429 ili serverske greške, slanje se ponavlja nakon 3, 10, 30 i zatim svakih 60 sekundi. Istek sesije čeka ponovnu prijavu istog korisnika. Trajno odbijen zahtev se uklanja iz slanja, a aplikacija čuva razlog i prikazuje ga i van detalja prijave, uključujući sledeće pokretanje sa istim nalogom.

Server odlučuje prema stanju prijave u trenutku obrade. Ako je prijava još na čekanju i revizija odgovara, otkazivanje uspeva. Ako je frizer već pozvao klijenta, server vraća `409` sa razlogom i aktuelnom prijavom. Mobilni klijent prikaže taj status i razlog odbijanja. Ako je prijava već otkazana, drugo otkazivanje potvrđuje istu nameru bez dodatne promene. Server pamti ključ i ishod u PostgreSQL-u u istoj transakciji sa promenom reda. Ključ nema automatski rok isteka. Ponovljeni ključ sa istim zahtevom vraća sačuvan ishod, a promenjeno telo sa istim ključem dobija `409`.

### Proba za odbranu

1. Prijavi se kao Boris i otvori „Moj red”. Sačekaj uspešno osvežavanje. Zaustavi server sa `docker compose stop server`, pa ponovo pokreni Android i otvori listu i detalj. Proveri poslednje podatke, vreme osvežavanja i poruku o vezi. Za probu odjave, odjavi se dok server stoji i proveri obaveštenje na ekranu za prijavu. Vrati server sa `docker compose start --wait server` i prijavi se kao Filip.
2. Na svežim demo podacima kao Boris otvori prijavu za farbanje u salonu Frizeraj Dorćol. Dok server stoji, potvrdi otkazivanje i ponovo pokreni Android. Proveri oznaku „Otkazivanje čeka slanje”. Vrati server i ostavi aplikaciju aktivnu dok se status promeni u „Otkazan”.
3. Za odvojenu probu sukoba koristi sveže demo podatke. Prekini vezu samo na Androidu i zabeleži otkazivanje Borisove prijave za farbanje. U backoffice-u postavi Jelenu na „Radi”, tako da joj server dodeli Borisovu prijavu. Vrati vezu na Androidu. Na oba klijenta prikaži status „Pozvan”, a na telefonu i razlog odbijanja.
4. U web backoffice-u učitaj red, zaustavi server i klikni „Osveži”. Proveri poruku o vezi, ponovo pokreni server i klikni „Pokušaj ponovo”.

Provera prekida usred slanja je u `tools/kt3_cancellation_acceptance_test.dart`. Test pošalje zahtev stvarnom serveru, prekine HTTP odgovor posle upisa, ponovo otvori SQLite i proveri isti ključ i jednu promenu revizije. Isti fajl proverava i serverski odgovor na sukob između poziva i otkazivanja. Pokreni ga nad zasebnom, svežom probnom bazom jer testovi menjaju prijave:

```powershell
$env:API_PORT = '18083'
$env:FRIZERAJ_TEST_URL = 'http://localhost:18083'
docker compose -p frizeraj-kt3-test --env-file .env.example up --build --wait
flutter test tools/kt3_cancellation_acceptance_test.dart
docker compose -p frizeraj-kt3-test --env-file .env.example down --volumes
Remove-Item Env:API_PORT, Env:FRIZERAJ_TEST_URL
```

Zajedničke Dart pakete `domain`, `use_cases` i `blocs` proveri komandom `dart test -p vm,chrome` iz foldera svakog paketa.

### Najbliži saloni

Na Androidu otvori „Saloni” i dodirni „Najbliži”. Posle dozvole, redosled se računa prema udaljenosti od lokacije uređaja do koordinata salona. U emulatoru možeš postaviti lokaciju u Zemunu (44.8452, 20.4099) i proveriti da se Salon Zemun pojavi prvi. Ako odbiješ dozvolu, probaj pretragu po adresi „Njegoševa” ili sortiranje po čekanju. Koordinate uređaja ostaju u memoriji aplikacije.

Za probu na platformi bez Kotlin dodatka, iz foldera `apps/mobile`:

```powershell
flutter run -d chrome --dart-define=FRIZERAJ_FAKE=true
```

Flutter i Kotlin koriste ugovor iz `plugins/frizeraj_location/pigeons/location_api.dart`. Posle izmene ugovora pokreni `dart run pigeon --input pigeons/location_api.dart` iz foldera `plugins/frizeraj_location`.

## KT2 — server i korisnici

Klijent vidi svoje prijave, poziciju i zbirno stanje reda. Osoblje vidi i obrađuje prijave salona. Istovremene promene reda zaključavaju isti salon u bazi, nakon čega zajednički domen radi proveru i dodelu. Klijenti na zahtev osvežavaju podatke.

Backoffice podržava izbor strelicama, `Ctrl+Enter` za početak i završetak usluge, `Ctrl+R` za osvežavanje i `Esc` za zatvaranje detalja. Sužavanje prozora menja tabelu u listu uz očuvan izbor.
