import 'package:drift/drift.dart';

part 'lokalna_baza.g.dart';

class JavniPodaci extends Table {
  TextColumn get kljuc => text()();
  TextColumn get ponude => text()();
  TextColumn get univerziteti => text()();
  DateTimeColumn get osvezeno => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {kljuc};
}

class PodaciStudenta extends Table {
  TextColumn get idStudenta => text()();
  TextColumn get student => text()();
  TextColumn get sacuvane => text()();
  DateTimeColumn get osvezeno => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {idStudenta};
}


class SacuvanePrijave extends Table {
  TextColumn get id => text()();
  TextColumn get idStudenta => text()();
  TextColumn get sadrzaj => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [JavniPodaci, PodaciStudenta, SacuvanePrijave])
class LokalnaBaza extends _$LokalnaBaza {
  LokalnaBaza(super.executor);

  @override
  int get schemaVersion => 1;
}
