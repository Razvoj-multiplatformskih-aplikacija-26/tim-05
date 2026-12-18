# Pravilo sukoba i ista namera

Ovo pravilo važi kada dva korisnika menjaju istu prijavu, a bar jedan od njih nema mrežu (npr. student povuče prijavu u avionu, a koordinator je u međuvremenu odbije u backoffice-u). Kada se veza vrati, o ishodu odlučuje server.

## Pravilo

**Važi izmena koja prva stigne na server, ako je prelaz iz stanja koje je tada na serveru dozvoljen.**

- Server svaku operaciju proverava nad stanjem koje je kod njega (ne nad stanjem koje je uređaj video). Upis je uslovan: `UPDATE … WHERE stanje = <stanje koje je pročitano>`, pa ni dve istovremene operacije ne mogu obe da prođu ako se isključuju.
- Ako prelaz više nije dozvoljen (tabela prelaza: `dozvoljenPrelaz` u `packages/domain/lib/src/prijava/stanje_prijave.dart`), operacija se **odbija**: `409 invalid-transition`, uz stanje sa servera (`from`) i, kada je koordinator odbio prijavu, njegov razlog.
- Ako prelaz i dalje jeste dozvoljen, operacija **prolazi** i kada je stanje u međuvremenu promenjeno (npr. koordinator stavi prijavu na listu čekanja, pa je drugi koordinator prihvati).

Kod: `promeniPrijavu` u `packages/use_cases/lib/src/promena_stanja.dart` (isti use case koriste i server i klijenti).

### Zašto baš ovo pravilo (iz naše teme)

- Stanje prijave nije podatak koji korisnik slobodno uređuje, već odluka: koordinator odlučuje o mestu, a student o tome da li odustaje. README, zahtev 2, određuje ko sme koji prelaz. Pravilo „prva važi, ako je prelaz dozvoljen" znači da se ta pravila poštuju i kada operacije stignu kasno.
- Povučena ili odbijena prijava više ne drži mesto, a o mestima odlučuje server (KT2). Da kasno stigla operacija „pregazi" odluku, mesto bi moglo da se zauzme za prijavu koja je već povučena.
- Student sme da povuče i prihvaćenu prijavu (README, zahtev 2: „prihvaćeno mesto potvrđuje ili prijavu povlači"). Zato povlačenje koje stigne posle prihvatanja prolazi i oslobađa mesto.

### Odbačene mogućnosti

| Mogućnost | Zašto nije izabrana |
|---|---|
| Poslednja izmena važi | Povlačenje sa telefona koje stigne sat kasnije bi obrisalo odbijanje i razlog koordinatora; prihvatanje koje stigne posle povlačenja bi zauzelo mesto za studenta koji je odustao. |
| Korisnik bira | Student ne može da bira umesto koordinatora (prava pristupa), a koordinator ne može da poništi studentovo povlačenje. Nema korisnika koji sme da izabere oba ishoda. |
| Verzija zapisa (`If-Match`) | Odbila bi i operacije koje su i dalje smislene (npr. prihvatanje posle stavljanja na listu čekanja), iako ih tabela prelaza dozvoljava. |

## Ista namera nije sukob

Kada je prijava već u stanju u koje je operacija htela da je dovede, oba uređaja su zabeležila isto. Server tada vraća **uspeh** (`200`) sa stanjem koje je kod njega i ništa ne upisuje ponovo (`istaNamera` u `stanje_prijave.dart`).

| Prva operacija | Druga operacija | Ishod druge |
|---|---|---|
| povlačenje | povlačenje (drugi uređaj, ili odbijanje mesta) | 200, prijava ostaje povučena sa vremenom prvog povlačenja |
| prihvatanje | prihvatanje (drugi koordinator) | 200, upisan ostaje prvi koordinator |
| lista čekanja | lista čekanja | 200 |
| odbijanje | odbijanje | 200, važi razlog prvog odbijanja |
| potvrda mesta | potvrda mesta (drugi uređaj) | 200 |
| nov nacrt (id sa telefona) | isti nacrt ponovo, sa drugim ključem (npr. ključ je istekao posle 24 h) | 201, vraća postojeći nacrt, nema drugog upisa |

Ista namera se razlikuje od ponovljenog zahteva: isti zahtev sa istim `Idempotency-Key` server ne obrađuje ponovo, nego vraća sačuvan odgovor (`Idempotent-Replayed: true`). Ista namera su dve **različite** operacije (dva uređaja, dva ključa) sa istim ciljem.

## Tabela ishoda

Dve operacije nad istom **poslatom** prijavom; prva je stigla na server, pa druga.

| prva ↓ / druga → | povuci | prihvati | lista čekanja | odbij |
|---|---|---|---|---|
| **povuci** | ista namera | odbijena | odbijena | odbijena |
| **prihvati** | prolazi (mesto se oslobađa) | ista namera | odbijena | odbijena |
| **lista čekanja** | prolazi | prolazi | ista namera | prolazi |
| **odbij** | odbijena (sa razlogom) | odbijena | odbijena | ista namera |

Tabelu proverava test `tabela ishoda` u `packages/use_cases/test/pravilo_sukoba_test.dart`; sukob i istu nameru na pravom serveru i bazi proverava grupa `pravilo sukoba` u `apps/server/test/erasmus_test.dart`.

## Koja operacija može biti odbijena i šta korisnik vidi

- **Koordinator (backoffice, uz mrežu):** odluka o prijavi koja je u međuvremenu povučena, odbijena ili prihvaćena. Ekran pokazuje poruku „Promena nije moguća: prijava je u međuvremenu …", tabela se osvežava sa servera i nudi samo odluke dozvoljene u novom stanju.
- **Student (mobilna aplikacija, i bez mreže):** povlačenje prijave koju je koordinator u međuvremenu odbio. Operacija izlazi iz reda i ne šalje se ponovo, prijava se vraća na stanje sa servera, a student vidi poruku sa razlogom koordinatora: „Promena nije moguća: prijava je u međuvremenu odbijena. Razlog: …". Poruku vidi i kada nije na ekranu te prijave ili je aplikacija u međuvremenu bila ugašena, dok je ne potvrdi sa „U redu".
- **Student, nacrt bez mreže:** nov nacrt za ponudu za koju u međuvremenu već postoji nezavršena prijava (npr. napravljena sa drugog telefona) server odbija po istom pravilu domena: „Već imate prijavu na ovu ponudu. Nastavite je iz profila." Nacrt izlazi iz reda i nestaje sa telefona (server ga nije primio), a poruka stoji do „U redu". Izmena nacrta važi po istom pravilu: prolazi i kada je nacrt u međuvremenu poslat sa drugog telefona (poslata prijava sme da se menja dok koordinator ne odluči), a odbija se kada je koordinator već odlučio („Prijava se više ne može menjati jer je koordinator već odlučio."); prijava na telefonu tada dobija stanje sa servera. Nov nacrt i istu nameru proverava grupa `nacrt napravljen bez mreže` u `apps/server/test/erasmus_test.dart`.
