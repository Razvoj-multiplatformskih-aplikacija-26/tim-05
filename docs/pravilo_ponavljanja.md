# Red operacija i pravilo ponavljanja

Mobilna aplikacija radi bez mreže. Operacija koju student napravi bez veze upisuje se u **trajni red** u lokalnoj bazi (tabela `RedOperacija`), a ekran je odmah prikazuje sa oznakom **„čeka slanje"**. Red je šalje serveru sam, kada veza postoji.

## Koja operacija radi bez mreže, a koja ne sme

| Operacija | Bez mreže | Zašto |
|---|---|---|
| povlačenje poslate prijave (i one na listi čekanja) | **da**, kroz red | ne zavisi od roka ni od mesta; student odustaje, a to sme uvek dok koordinator nije odlučio drugačije (pravilo sukoba) |
| nacrt prijave (nov i izmena nacrta) | **da**, kroz red | nacrt nije poslata prijava: ne proverava rok ni broj aktivnih prijava; README, zahtev 4: student „može da popunjava formular" bez signala |
| slanje prijave | ne | rok proverava server po svom vremenu |
| izmena poslate prijave | ne | o poslatoj prijavi koordinator možda već odlučuje |
| potvrda i odbijanje mesta | ne | o mestima odlučuje server; mesto može da se zauzme samo jednom |
| brisanje prijave, izmena profila, čuvanje ponude, prijava na nalog | ne | vidi `apps/mobile` poruke `SamoUzMrezu` |

## Ključ operacije

- Ključ (`Idempotency-Key`, nasumičan UUID v4) nastaje **kada se operacija upiše u red**, u istoj transakciji u kojoj se menja prijava na telefonu (`LokalniIzvorPregleda._uRed`). Nema izmene bez operacije ni operacije bez izmene.
- Za **nov nacrt** u istoj transakciji nastaje i **id prijave** (takođe UUID v4). Server ga prihvata (polje `id` u telu `POST /api/v1/applications`), pa se posle slanja ništa ne preimenuje: izmena nacrta koja čeka iza njega u redu ide na isti id, a ekran koji je otvoren ostaje na istoj prijavi.
- Isti ključ ide uz **svaki** pokušaj, i posle gašenja aplikacije (čuva se u bazi).
- Server za isti ključ i isto telo vraća sačuvan odgovor i ne pravi novi efekat; isti ključ sa drugim telom odbija (`422`). Ključ pamti **24 sata** (`apps/server/lib/src/kljucevi_operacija.dart`).

## Kada red šalje

- **odmah** posle nove operacije (ako veza postoji);
- posle svakog **uspešnog osvežavanja**: pri pokretanju aplikacije, pri otvaranju Početne i Profila, povlačenjem nadole;
- **po tajmeru, na 30 sekundi** (osvežavanje u `PonudeBloc`): tako se primeti povratak veze, bez akcije korisnika.

Operacije se šalju **jedna po jedna, najstarija prva**, i **samo za korisnika koji je prijavljen na telefonu** (kolona `idKorisnika`). Operacija drugog korisnika se ne šalje i ne vidi; čeka da se njen korisnik ponovo prijavi.

## Pravilo ponavljanja

Odgovor na prvu operaciju u redu odlučuje šta red radi. U kodu je to na jednom mestu: `packages/use_cases/lib/src/pravilo_ponavljanja.dart` (`odlukaPosleOdgovora`, `odlukaPosleKvara`).

| Odgovor servera | Odluka | Šta red radi |
|---|---|---|
| `2xx` | primljena | izlazi iz reda; prijava sa servera ide u lokalnu bazu |
| `2xx` sa `Idempotent-Replayed: true` (sačuvan odgovor) | primljena | izlazi iz reda; prijava se **čita ponovo**, jer sačuvan odgovor opisuje stanje iz prve obrade |
| nema veze, istek vremena (10 s), `5xx`, `409 idempotency-key-in-use` | ponovo | ostaje prva u redu; šalje se pri **sledećoj prilici** (vidi „Kada red šalje"); bez ograničenja broja pokušaja, jer operacija ne sme da se izgubi |
| `401` (prijava je istekla) | staje | red staje dok se **isti** korisnik ponovo ne prijavi; operacija ostaje |
| `409` sukob (`invalid-transition`), `403`, `404`, `422` (pravilo domena ili ključ za drugi zahtev), ostali `4xx` | odbijena | **izlazi iz reda i ne šalje se ponovo**; prijava se vraća na stanje sa servera; korisnik vidi razlog (vidi ispod) |

Dva odgovora `409` razlikuje polje `code` u telu: `idempotency-key-in-use` znači „isti ključ se još obrađuje" (ponovo), a `invalid-transition` je sukob (odbijena).

## Radnja uz mrežu nad prijavom koja čeka slanje

Radnja koja ide pravo na server (slanje nacrta, brisanje, potvrda mesta) nad prijavom čija operacija čeka u redu prvo pokrene red, da operacija stigne **pre** nje. Ako red ne može da je pošalje, radnja se ne šalje i korisnik vidi „Nema veze sa serverom." uz razlog zašto radnja radi samo uz mrežu.

## Čije vreme važi

Za nacrt važi takođe **vreme servera**: kada nacrt stigne, server beleži kada je napravljen. Nacrt nema rok, pa vreme telefona ništa ne odlučuje.

Za povlačenje važi **vreme servera** (kada je operacija stigla): povlačenje ne zavisi od roka, a server beleži vreme svake promene stanja. Telefon do slanja prikazuje svoje vreme, a posle slanja vreme sa servera. Vreme telefona se nigde ne šalje, pa pomeranje sata ne može da zaobiđe nijedno pravilo.

## Odbijena operacija i šta korisnik vidi

- Operacija ostaje u tabeli samo kao obaveštenje (kolona `problem`), više se ne šalje.
- Prijava na telefonu dobija stanje sa servera (npr. „Odbijena" sa razlogom koordinatora).
- Poruka stoji na dnu **Početne i Profila** (iznad oznake veze), i posle ponovnog pokretanja aplikacije, dok student ne pritisne **„U redu"**. Primer: „Povlačenje prijave (Beč) nije prihvaćeno. Promena nije moguća: prijava je u međuvremenu odbijena. Razlog: …". Pravilo o tome šta važi je u `docs/pravilo_sukoba.md`.

## Odjava i istek sa neposlatim operacijama

- Neposlate operacije se **ne brišu** ni pri odjavi ni pri isteku prijave.
- Odjava sa neposlatim operacijama (ili bez veze) prvo pita: „Odjaviti se pre slanja izmena?" i kaže broj neposlatih izmena, da ostaju na telefonu i da se šalju kada se isti korisnik ponovo prijavi, ne u ime drugog korisnika.
