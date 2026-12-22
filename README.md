# Prijave za Erasmus razmenu

Sistem za prijave na Erasmus razmenu. Studenti preko mobilne aplikacije pregledaju ponude partnerskih univerziteta i prijavljuju se na njih, a koordinatori iz backoffice aplikacije objavljuju ponude i obrađuju prijave. Ponude sa uslovima i rokovima javno su dostupne na vebu.

Sistem pokriva samo prijavu na razmenu, a ne ceo Erasmus proces.

## Tim

| Ime i prezime | Broj indeksa | Grupa | GitHub nalog |
| --- | --- | --- | --- |
| Ivona Stevanović | SI 84/24 | 413 | [IvonaStevanovic](https://github.com/IvonaStevanovic) |
| Vojislav Mitrović | SI 87/24 | 413 | [vojafull](https://github.com/vojafull) |

## Zahtevi za temu

1. **Uloge.** Sistem koriste studenti i koordinatori partnerskih univerziteta. Student upravlja samo svojim prijavama, a koordinator objavljuje ponude svog univerziteta i odlučuje samo o prijavama na njih.
2. **Stanja.** Prijava je prvo u pripremi, dok student popunjava formular, a zatim je poslata. Koordinator je prihvata, odbija ili stavlja na listu čekanja, a student prihvaćeno mesto potvrđuje ili prijavu povlači. Student može da obriše povučenu ili odbijenu prijavu.
3. **Pravila.** Prijava se šalje pre roka, uz traženi prosek i nivo jezika, a student može imati najviše tri aktivne prijave i samo jednu nezavršenu prijavu na istu ponudu. Motivaciono pismo je obavezno i ima najviše 1500 znakova. Prosek je između 6,00 i 10,00. Broj prihvaćenih studenata ne sme preći broj mesta u ponudi, a student može potvrditi samo jedno mesto po semestru, pa se tada povlače njegove ostale prijave za isti semestar i za taj semestar više ne može da šalje nove prijave. To zavisi od prijava drugih studenata, pa konačno odlučuje server.
4. **Rad bez mreže.** Student i bez signala vidi svoje poslate prijave i njihova stanja, može da popunjava formular za prijavu i da povuče poslatu prijavu; izmene se šalju kada se veza vrati.
5. **Posao za osoblje.** Koordinator pregleda i upoređuje sve prijave na ponude svog univerziteta i prati popunjenost mesta, što je posao za veći ekran.
6. **Javni sadržaj.** Ponude partnerskih univerziteta, sa uslovima, brojem mesta i rokovima, može da pogleda svako zainteresovan, bez prijave i bez preuzimanja mobilne aplikacije. Ove stranice traže i studenti koji tek razmišljaju o razmeni, pa ima smisla da budu vidljive i u pretraživačima.

## Delovi sistema

| Deo | Korisnici | Tehnologija | Platforme |
| --- | --- | --- | --- |
| Mobilna aplikacija | studenti | Flutter | Android, iOS |
| Backoffice | koordinatori | Flutter | macOS, Windows, veb |
| Javni veb | svi posetioci | Jaspr | pregledač |
| Server | ostali delovi sistema | Relic, PostgreSQL | Linux, Windows |
| Domenski paket | svi delovi sistema | Dart | sve |

Svi delovi koriste isti domenski paket, u kome su model i pravila. Server čuva podatke i ponovo proverava svako pravilo.

## Rad bez mreže

### Izabrani klijent: mobilna aplikacija

**Čiji posao staje bez mreže i koliko dugo.** Bez mreže ostaje student. Prijave na razmenu radi u pokretu: u prevozu i na fakultetu između predavanja, a kada putuje na razgovor ili je već u inostranstvu, i u avionu ili bez roaming-a. Prekidi traju od nekoliko minuta (podzemni prolaz, lift, slab signal u učionici) do nekoliko sati (let, dolazak u drugu zemlju bez lokalne SIM kartice). Ako aplikacija tada ne radi, student ne vidi gde mu prijave stoje, a pismo koje je počeo da piše čeka da se veza vrati (README, zahtev 4).

**Šta student tada mora da vidi i uradi.**

- vidi ponude koje je već video (uslovi, rok, broj mesta), svoj profil i **svoje prijave sa stanjima** (Početna, Ponuda, Profil, Moja prijava), uz oznaku veze i vreme poslednjeg osvežavanja;
- **popunjava formular**: nov nacrt i izmena nacrta čuvaju se na telefonu i šalju se kada se veza vrati;
- **povlači poslatu prijavu** (i onu na listi čekanja): odluka da odustane ne zavisi od roka ni od mesta;
- zakazuje **podsetnik pred rok** (zakazuje ga sam telefon).

Bez mreže namerno **ne** radi ono o čemu odlučuje server po svom vremenu ili po tuđim podacima: slanje prijave (rok), potvrda i odbijanje mesta (broj mesta), brisanje prijave, izmena profila (od proseka i jezika zavise uslovi), čuvanje ponude i prijava na nalog (lozinka). Ekran tada kaže „Nema veze sa serverom." i zašto radnja radi samo uz mrežu.

**Koliko uređaja menja iste podatke.** Prijavu menjaju najmanje dva uređaja: studentov telefon (nacrt, povlačenje, potvrda mesta) i backoffice koordinatora (prihvatanje, lista čekanja, odbijanje). Student može imati i drugi telefon. Zato postoji pravilo sukoba (`docs/pravilo_sukoba.md`).

**Zašto nije izabran backoffice.** Koordinator radi u kancelariji univerziteta, na računaru sa stalnom vezom, i njegov posao (README, zahtev 5) je da upoređuje **sve** prijave na ponudu i odlučuje o mestima. Te odluke zavise od tuđih prijava i od broja mesta, pa ih konačno donosi server (README, zahtev 3); odluka doneta bez mreže nad starim podacima mogla bi da dodeli mesto koje je u međuvremenu zauzeto. Backoffice zato radi uz mrežu: kada veze nema, u pregledaču i na desktopu kaže „Nema veze sa serverom. Prikazani su podaci od HH:MM." i sam proverava vezu na 30 s. Da je izabran backoffice, lokalna baza, red operacija i oznaka „čeka slanje" bili bi u `apps/backoffice` (ekran prijava i odluke koordinatora), a mobilna bi radila samo uz mrežu.

### Šta je na telefonu i šta se briše

| Šta | Gde (drift, SQLite) | Kada se briše |
|---|---|---|
| javne ponude i univerziteti, kako su stigli sa poslednjim osvežavanjem | `JavniPodaci` (JSON odgovora) | nikad; isti su za svakoga |
| profil studenta, sačuvane ponude, njegove prijave | `PodaciStudenta`, `SacuvanePrijave` | pri odjavi (i bez mreže), isteku prijave i prijavi drugog korisnika |
| zapamćen prijavljen korisnik (za pokretanje bez mreže) | `PrijavljeniKorisnik` | isto kao gore |
| neposlate i odbijene operacije, sa ključem | `RedOperacija` | ne brišu se tiho; šalju se samo u ime korisnika koji ih je napravio; odbijena nestaje posle „U redu" |

Unapred se čuva ono što je stiglo poslednjim uspešnim osvežavanjem (pri pokretanju, otvaranju ekrana, povlačenju nadole i na 30 s); posebnog preuzimanja unapred nema. Token je u bezbednom skladištu uređaja (KT2).

**Odjava bez mreže** prvo pita: „Odjaviti se bez veze sa serverom?" i objašnjava da do povratka veze niko ne može da se prijavi na ovom telefonu. Kada ima neposlatih izmena, kaže i koliko ih je i da se šalju kada se isti korisnik ponovo prijavi, ne u ime drugog. **Istek prijave** briše podatke studenta, a neposlate operacije ostaju i čekaju istog korisnika.

### Operacije bez mreže, ključ i pravila

- Povlačenje prijave, nov nacrt i izmena nacrta upisuju se u **trajni red** u istoj transakciji kao i izmena na telefonu; ekran ih odmah prikazuje sa oznakom **„čeka slanje"**.
- Svaka operacija dobija **ključ** (UUID v4, zaglavlje `Idempotency-Key`) kada se upiše u red; nov nacrt u istom trenutku dobija i **id** (UUID v4), koji server prihvata. Server ključ pamti **24 sata**.
- Red šalje sam: odmah, posle svakog uspešnog osvežavanja (i pri pokretanju) i na 30 s, jednu po jednu operaciju, najstariju prvu.
- Važi **vreme servera**: kada je operacija stigla.
- Pravilo ponavljanja (koje greške se šalju ponovo, kada red staje, šta je odbijeno): **`docs/pravilo_ponavljanja.md`**.
- Pravilo sukoba, ista namera i šta korisnik vidi kada je operacija odbijena: **`docs/pravilo_sukoba.md`**. Odbijena operacija izlazi iz reda, prijava se vraća na stanje sa servera, a poruka sa razlogom stoji na dnu Početne i Profila, i posle ponovnog pokretanja, dok student ne pritisne „U redu".

### Podsetnik pred rok (sopstveni plugin)

Mogućnost uređaja koju tema koristi je **lokalno obaveštenje dan pre roka ponude**: rok je pravilo teme, a propušten rok znači izgubljenu razmenu. Plugin je `plugins/podsetnik_za_rok`: veza Darta i Kotlina je definisana Pigeon-om (`pigeons/podsetnik_api.dart`), nativni kôd je u Kotlinu (Android), a aplikacija ga koristi kroz port `PodsetniciZaRok` u `packages/use_cases`.

| Platforma | Šta korisnik vidi |
|---|---|
| Android 13+ | pitanje za dozvolu, pa „Podsetnik je zakazan za …" i obaveštenje dan pre roka |
| Android, dozvola odbijena ili obaveštenja isključena | „Podsetnik nije zakazan: obaveštenja nisu dozvoljena. Dozvolite ih u podešavanjima telefona." |
| iOS (i druge platforme bez implementacije) | „Podsetnik nije dostupan na ovom uređaju." |

Za demonstraciju (rokovi u početnim podacima su daleko): `flutter run --dart-define=PODSETNIK_ODMAH=true` šalje obaveštenje odmah.

### Kako se proverava rad bez mreže

Prekid veze: `docker compose stop server` (ili avionski režim na emulatoru, ili isključen Wi-Fi), povratak: `docker compose start server`. Na Početnoj, Profilu, ponudi i detalju prijave traka na dnu pokazuje stanje veze i vreme poslednjeg osvežavanja. Svaki korak kreće od početnih podataka (`docker compose down -v && docker compose up -d`), mobilna kao `student1`.

1. **Poslednji podaci:** osveži Početnu, zaustavi server, povuci nadole → traka „Nema veze sa serverom. Prikazani su podaci od …", podaci ostaju.
2. **Pokretanje bez mreže:** ugasi aplikaciju dok server ne radi, pokreni je → „Nastavi kao student1", ponude, profil i prijave sa telefona.
3. **Operacija bez mreže, gašenje, povratak veze:** bez veze povuci prijavu **Beč, TU Wien** → „Povučena · čeka slanje"; ugasi i pokreni aplikaciju; pokreni server → za najviše 30 s oznaka nestane. `docker compose exec -T db psql -U erasmus -d erasmus -tAc "select stanje from prijave where id = 'p-2'"` → `povucena`, a ključ je jedan.
4. **Nacrt bez mreže:** posle koraka 3 (tri aktivne prijave postanu dve), bez veze Početna → **Upsala** → „Prijavi se" → pismo → „Sačuvaj" → Profil: „U pripremi · čeka slanje"; posle povratka veze nacrt je na serveru, sa istim id-em.
5. **Sukob (dva uređaja):** `student2` na telefonu bez veze povuče **Milano** i ugasi aplikaciju; `koordinator1` u backoffice-u odbije Markovu prijavu sa razlogom; pokreni server i aplikaciju → na dnu ekrana „Povlačenje prijave (Milano) nije prihvaćeno. … Razlog: …", prijava je „Odbijena" na oba uređaja.
6. **Odjava i drugi korisnik:** bez veze i sa neposlatom operacijom odjava pita i kaže broj neposlatih izmena; prijava `student2` na istom telefonu ne vidi Andrejeve podatke ni njegovu operaciju, a ona se pošalje tek kada se `student1` ponovo prijavi.
7. **Isti ključ, ista namera, sukob na serveru:** `bash tool/rad_bez_mreze.sh` (posle `down -v` i `up -d`) → „Uspelo: 16, palo: 0".
8. **Backoffice u pregledaču:** `flutter run -d chrome --web-port 8081`, zaustavi server → „Nema veze sa serverom. Prikazani su podaci od HH:MM." i „Pokušaj ponovo"; posle pokretanja servera sam se vrati na „Na mreži".
9. **Plugin:** Android emulator (13+), `flutter run --dart-define=PODSETNIK_ODMAH=true`, ponuda → „Podseti me dan pre roka" (dozvoli, pa i odbij posle `adb uninstall rs.raf.erasmus.mobile`); na iOS simulatoru ista radnja kaže „Podsetnik nije dostupan na ovom uređaju."

Javni veb (Jaspr) se pravi u KT4 i radi uz mrežu.

## Pokretanje

Potrebni su Docker (Docker Desktop na macOS-u i Windows-u), Git i Flutter 3.47 (`flutter --version`). Za aplikacije još:

- mobilna: Android Studio sa emulatorom, ili Xcode sa iOS simulatorom (macOS);
- backoffice na Windows-u: Visual Studio sa „Desktop development with C++" i komponentom **„C++ ATL for latest v143 build tools"** (traži je `flutter_secure_storage`);
- backoffice na macOS-u: Xcode.

### Baza i server

Iz korena repozitorijuma, posle kloniranja:

```sh
cp .env.example .env      # Windows (PowerShell): copy .env.example .env
docker compose up -d
```

`.env` se ne menja: razvojne vrednosti iz `.env.example` su dovoljne. Jedna komanda podiže tri servisa:

| Servis | Šta radi | Adresa |
| --- | --- | --- |
| `db` | PostgreSQL 17 | `localhost:5435` |
| `migrate` | dbmate primeni šemu iz `apps/server/migrations`, pa izlazi | — |
| `server` | server u Dartu na Relic-u 1.2.0, slika iz `apps/server/Dockerfile` | http://localhost:8080 |

Kada je baza prazna, server pri pokretanju upisuje početne podatke (univerzitete, ponude, studente, prijave u svim stanjima i naloge). Lozinke su u bazi samo kao Argon2id heš.

Provera: `docker compose ps -a` (servis `migrate` je `Exited (0)`) i `curl localhost:8080/health` (odgovor `ok`; u PowerShell-u `curl.exe`).

| Komanda | Šta radi |
| --- | --- |
| `docker compose logs server` | ispis servera; `logs migrate` za migracije |
| `docker compose up -d --build server` | nova slika servera posle izmene u `apps/server` ili u paketima koje server koristi |
| `docker compose stop server` / `start server` | zaustavlja i ponovo pokreće server (provera „server ne radi") |
| `docker compose down` | gasi sistem, podaci ostaju |
| `docker compose down -v` | gasi sistem i briše bazu; sledeći `up -d` kreće od početnih podataka |

Lozinka baze, `DEMO_PASSWORD`, `JWT_SECRET`, trajanje prijave (`SESSION_TTL_MINUTES`) i portovi su u `.env`, koji nije u git-u.

### Aplikacije

Prvo iz korena `flutter pub get`, pa svaka aplikacija u svom terminalu.

Mobilna aplikacija (studenti):

```sh
cd apps/mobile
flutter run               # izabrati Android emulator ili iOS simulator
```

Server se nalazi bez izmene koda: Android emulator ga vidi na `10.0.2.2:8080`, iOS simulator na `localhost:8080`. Za fizički telefon: `flutter run --dart-define=SERVER_URL=http://<IP računara>:8080`.

Podsetnik pred rok (plugin) traži Android emulator sa Androidom 13 ili novijim za pitanje o dozvoli; prva gradnja za Android prevodi i Kotlin kôd plugin-a. `--dart-define=PODSETNIK_ODMAH=true` šalje obaveštenje odmah, za demonstraciju.

Backoffice (koordinatori):

```sh
cd apps/backoffice
flutter run -d macos      # ili -d windows, ili -d chrome --web-port 8081
```

U pregledaču je port **8081** obavezan: server prihvata pozive iz pregledača samo sa adresa iz `CORS_ORIGINS` u `.env`.

### Demo nalozi

Lozinka za sve naloge je `DEMO_PASSWORD` iz `.env` (iz `.env.example`: `erasmus-demo`).

| Nalog | Uloga | Aplikacija | Napomena |
| --- | --- | --- | --- |
| `student1` | student | mobilna | Andrej Aleksić; prijave u svim stanjima |
| `student2` | student | mobilna | Marko Petrović |
| `koordinator1` | koordinator | backoffice | Politecnico di Milano |
| `koordinator2` | koordinator | backoffice | Università di Bologna |

Ponude su javne: mobilna aplikacija ih prikazuje i bez prijave. Koordinator u mobilnoj aplikaciji i student u backoffice-u dobijaju poruku da je to pogrešna aplikacija.

### Pozivi mimo aplikacije

Skripta šalje serveru pozive koje aplikacija ne bi poslala (prekršeno pravilo, akcija koordinatora sa studentskim tokenom, tuđ zapis, bez prijave, dva istovremena prihvatanja poslednjeg mesta) i proverava status i kôd greške:

```sh
docker compose down -v && docker compose up -d
bash tool/pozivi_mimo_aplikacije.sh       # Windows: u Git Bash-u
```

Skripta menja podatke; posle nje ponovo `docker compose down -v && docker compose up -d`.

Rad bez mreže na strani servera (isti ključ dvaput, isti ključ za drugi zahtev, ista namera, nacrt sa id-em sa telefona, sukob sa razlogom koordinatora):

```sh
docker compose down -v && docker compose up -d
bash tool/rad_bez_mreze.sh                # Windows: u Git Bash-u; broj zapisa čita iz baze
```

### Testovi

| Folder | Komanda |
| --- | --- |
| `packages/domain`, `packages/use_cases`, `packages/blocs`, `packages/api_contract`, `packages/api_mapping`, `packages/api_client` | `dart test` |
| `packages/ui`, `apps/mobile`, `apps/backoffice`, `plugins/podsetnik_za_rok` | `flutter test` |
| `apps/server` | `dart test` (baza mora da radi: `docker compose up -d db`; testovi koriste posebne baze) |
| `packages/api_client` | `dart test test_server -p vm`: isti use case-ovi nad pokrenutim serverom (posle `down -v` i `up -d`) |