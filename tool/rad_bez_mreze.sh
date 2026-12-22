#!/usr/bin/env bash
# Rad bez mreže, strana servera (spec. KT3, stavke 2 i 3): isti ključ, ista namera i sukob.
# Pokretanje iz korena repozitorijuma, nad svežim početnim podacima:
#   docker compose down -v && docker compose up -d
#   bash tool/rad_bez_mreze.sh
# Na Windows-u u Git Bash-u. Broj zapisa čita iz baze (docker compose exec db). Skripta menja podatke,
# pa se posle nje ponovo radi `down -v` i `up -d`.
set -u

SERVER="${SERVER_URL:-http://localhost:8080}"
LOZINKA="${DEMO_PASSWORD:-erasmus-demo}"
API="$SERVER/api/v1"
NACRT_ID="0b9f3c1e-2d4a-4c8b-9e7f-1a2b3c4d5e6f"
uspelo=0
palo=0

token() {
  curl -s -X POST "$API/sessions" -H 'Content-Type: application/json' \
    -d "{\"username\":\"$1\",\"password\":\"$LOZINKA\"}" | sed -E 's/.*"token":"([^"]+)".*/\1/'
}

baza() {
  if [[ -n "${PSQL:-}" ]]; then
    psql "$PSQL" -tAc "$1"
  else
    docker compose exec -T db psql -U erasmus -d erasmus -tAc "$1"
  fi
}

ok() { echo "OK    $1"; uspelo=$((uspelo + 1)); }
pada() { echo "PALO  $1"; palo=$((palo + 1)); }

# zahtev <metod> <putanja> <token> <ključ ili -> [telo]: postavlja STATUS, PONOVLJEN i TELO.
zahtev() {
  local metod="$1" putanja="$2" tok="$3" kljuc="$4" telo="${5:-}"
  local zaglavlja
  zaglavlja=$(mktemp)
  local argumenti=(-s -D "$zaglavlja" -X "$metod" "$API$putanja" -H "Authorization: Bearer $tok")
  [[ "$kljuc" != "-" ]] && argumenti+=(-H "Idempotency-Key: $kljuc")
  [[ -n "$telo" ]] && argumenti+=(-H 'Content-Type: application/json' --data-binary @-)
  TELO=$(printf '%s' "$telo" | curl "${argumenti[@]}")
  STATUS=$(head -1 "$zaglavlja" | awk '{print $2}')
  PONOVLJEN=$(grep -i '^idempotent-replayed:' "$zaglavlja" | tr -d '\r' | awk '{print $2}')
  rm -f "$zaglavlja"
}

# ocekuj <opis> <status> <ponovljen: da|ne> [deo tela]
ocekuj() {
  local opis="$1" status="$2" ponovljen="$3" deo="${4:-}"
  local jeste=ne
  [[ "$PONOVLJEN" == "true" ]] && jeste=da
  if [[ "$STATUS" == "$status" && "$jeste" == "$ponovljen" && ( -z "$deo" || "$TELO" == *"$deo"* ) ]]; then
    ok "$status${deo:+ $deo}${PONOVLJEN:+ (sačuvan odgovor)}  $opis"
  else
    pada "očekivano $status (ponovljen: $ponovljen) $deo, dobijeno $STATUS (ponovljen: $jeste)  $opis"
    echo "      $TELO"
  fi
}

# broj <opis> <sql> <očekivano>
broj() {
  local dobijeno
  dobijeno=$(baza "$2" | tr -d '[:space:]')
  if [[ "$dobijeno" == "$3" ]]; then ok "$3  $1"; else pada "očekivano $3, dobijeno $dobijeno  $1"; fi
}

curl -sf "$SERVER/health" > /dev/null || { echo "Server ne radi na $SERVER (docker compose up -d)"; exit 1; }

S1=$(token student1)
S2=$(token student2)
TABLET=$(token student2)
K1=$(token koordinator1)

echo "== Isti zahtev dvaput sa istim ključem: isti odgovor, jedan efekat (stavka 2)"
zahtev POST /applications/p-2/withdrawal "$S1" telefon-1
ocekuj "povlačenje p-2 (TU Wien), ključ telefon-1" 200 ne '"kind":"withdrawn"'
PRVO="$TELO"
zahtev POST /applications/p-2/withdrawal "$S1" telefon-1
ocekuj "isto povlačenje, isti ključ" 200 da '"kind":"withdrawn"'
[[ "$TELO" == "$PRVO" ]] && ok "isti odgovor (isto vreme povlačenja)" || pada "drugi odgovor se razlikuje od prvog"
broj "ključ telefon-1 zapamćen jednom" "SELECT count(*) FROM kljucevi_operacija WHERE kljuc = 'telefon-1'" 1

echo "== Isti ključ, drugi zahtev: odbija se (stavka 2)"
zahtev POST /applications "$S1" telefon-1 '{"offerId":"po-8","letter":"Upsala me zanima.","submit":false}'
ocekuj "nov nacrt sa ključem povlačenja" 422 ne '"code":"idempotency-key-reused"'

echo "== Ista namera nije sukob (stavka 3, docs/pravilo_sukoba.md)"
zahtev POST /applications/p-2/withdrawal "$S1" tablet-1
ocekuj "povlačenje iste prijave sa drugog uređaja (drugi ključ)" 200 ne '"kind":"withdrawn"'
[[ "$TELO" == "$PRVO" ]] && ok "važi vreme prvog povlačenja" || pada "drugo povlačenje je promenilo prijavu"

NACRT="{\"id\":\"$NACRT_ID\",\"offerId\":\"po-8\",\"letter\":\"Upsala me zanima zbog programa.\",\"submit\":false}"
zahtev POST /applications "$S2" nacrt-1 "$NACRT"
ocekuj "nacrt napravljen bez mreže (id sa telefona)" 201 ne "\"id\":\"$NACRT_ID\""
zahtev POST /applications "$S2" nacrt-2 "$NACRT"
ocekuj "isti nacrt, drugi ključ (npr. ključ je istekao)" 201 ne "\"id\":\"$NACRT_ID\""
broj "jedan nacrt sa tim id-em" "SELECT count(*) FROM prijave WHERE id = '$NACRT_ID'" 1
zahtev POST /applications "$S1" drugi-telefon-1 "$NACRT"
ocekuj "id tuđeg nacrta" 404 ne '"code":"not-found"'
zahtev POST /applications "$S2" nacrt-3 '{"id":"p-2","offerId":"po-8","letter":"Upsala.","submit":false}'
ocekuj "id koji nije UUID v4" 400 ne '"code":"bad-request"'

echo "== Sukob: koordinator je odlučio pre nego što je stiglo povlačenje (stavka 3)"
zahtev POST /applications/p-11/rejection "$K1" - '{"reason":"Prednost su imali studenti sa višim prosekom."}'
ocekuj "koordinator odbija p-11 (Marko, Milano)" 200 ne '"kind":"rejected"'
zahtev POST /applications/p-11/withdrawal "$TABLET" telefon-2
ocekuj "povlačenje sa telefona stiže posle odbijanja" 409 ne '"code":"invalid-transition"'
[[ "$TELO" == *"Prednost su imali studenti sa višim prosekom."* ]] && ok "odgovor nosi razlog koordinatora" ||
  pada "odgovor ne nosi razlog koordinatora"
broj "prijava ostaje odbijena" "SELECT stanje FROM prijave WHERE id = 'p-11'" odbijena

echo
echo "Uspelo: $uspelo, palo: $palo"
echo "Podaci su promenjeni. Početni podaci: docker compose down -v && docker compose up -d"
[[ $palo -eq 0 ]]
