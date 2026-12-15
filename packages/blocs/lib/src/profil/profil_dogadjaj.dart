part of 'profil_bloc.dart';

sealed class ProfilDogadjaj {
  const ProfilDogadjaj();
}

final class ProfilZatrazen extends ProfilDogadjaj {
  const ProfilZatrazen();
}

final class ProfilKorisnikPromenjen extends ProfilDogadjaj {
  const ProfilKorisnikPromenjen(this.korisnik);

  final Korisnik? korisnik;
}

final class ProfilOsvezen extends ProfilDogadjaj {
  const ProfilOsvezen({this.gotovo});

  final Completer<void>? gotovo;
}

final class PovlacenjeZatrazeno extends ProfilDogadjaj {
  const PovlacenjeZatrazeno(this.id);

  final IdPrijave id;
}

final class PotvrdaMestaZatrazena extends ProfilDogadjaj {
  const PotvrdaMestaZatrazena(this.id);

  final IdPrijave id;
}

final class OdbijanjeMestaZatrazeno extends ProfilDogadjaj {
  const OdbijanjeMestaZatrazeno(this.id);

  final IdPrijave id;
}

final class BrisanjeZatrazeno extends ProfilDogadjaj {
  const BrisanjeZatrazeno(this.id);

  final IdPrijave id;
}

final class ProfilIzmenjen extends ProfilDogadjaj {
  const ProfilIzmenjen(this.student);

  final Student student;
}

final class PrikazProfilaPromenjen extends ProfilDogadjaj {
  const PrikazProfilaPromenjen(this.prikaz);

  final PrikazProfila prikaz;
}

final class ObavestenjeProfilaProcitano extends ProfilDogadjaj {
  const ObavestenjeProfilaProcitano();
}


final class OdbijanjePotvrdjeno extends ProfilDogadjaj {
  const OdbijanjePotvrdjeno(this.kljuc);

  final String kljuc;
}

final class _SnimakProfilaStigao extends ProfilDogadjaj {
  const _SnimakProfilaStigao(this.ko, this.snimak);

  final Korisnik ko;
  final SnimakPregleda? snimak;
}

