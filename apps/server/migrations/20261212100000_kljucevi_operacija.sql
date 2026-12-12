-- migrate:up
CREATE TABLE kljucevi_operacija (
  id_korisnika text NOT NULL REFERENCES korisnici (id) ON DELETE CASCADE,
  kljuc text NOT NULL CHECK (char_length(kljuc) BETWEEN 1 AND 255),
  otisak text NOT NULL,
  status int,
  tip_sadrzaja text,
  telo text,
  napravljen timestamptz NOT NULL,
  PRIMARY KEY (id_korisnika, kljuc)
);

CREATE INDEX kljucevi_operacija_po_starosti ON kljucevi_operacija (napravljen);

-- migrate:down
DROP TABLE kljucevi_operacija;