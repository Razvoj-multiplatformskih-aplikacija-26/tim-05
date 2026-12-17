// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lokalna_baza.dart';

// ignore_for_file: type=lint
class $JavniPodaciTable extends JavniPodaci
    with TableInfo<$JavniPodaciTable, JavniPodaciData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JavniPodaciTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kljucMeta = const VerificationMeta('kljuc');
  @override
  late final GeneratedColumn<String> kljuc = GeneratedColumn<String>(
    'kljuc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ponudeMeta = const VerificationMeta('ponude');
  @override
  late final GeneratedColumn<String> ponude = GeneratedColumn<String>(
    'ponude',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _univerzitetiMeta = const VerificationMeta(
    'univerziteti',
  );
  @override
  late final GeneratedColumn<String> univerziteti = GeneratedColumn<String>(
    'univerziteti',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _osvezenoMeta = const VerificationMeta(
    'osvezeno',
  );
  @override
  late final GeneratedColumn<DateTime> osvezeno = GeneratedColumn<DateTime>(
    'osvezeno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kljuc, ponude, univerziteti, osvezeno];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'javni_podaci';
  @override
  VerificationContext validateIntegrity(
    Insertable<JavniPodaciData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kljuc')) {
      context.handle(
        _kljucMeta,
        kljuc.isAcceptableOrUnknown(data['kljuc']!, _kljucMeta),
      );
    } else if (isInserting) {
      context.missing(_kljucMeta);
    }
    if (data.containsKey('ponude')) {
      context.handle(
        _ponudeMeta,
        ponude.isAcceptableOrUnknown(data['ponude']!, _ponudeMeta),
      );
    } else if (isInserting) {
      context.missing(_ponudeMeta);
    }
    if (data.containsKey('univerziteti')) {
      context.handle(
        _univerzitetiMeta,
        univerziteti.isAcceptableOrUnknown(
          data['univerziteti']!,
          _univerzitetiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_univerzitetiMeta);
    }
    if (data.containsKey('osvezeno')) {
      context.handle(
        _osvezenoMeta,
        osvezeno.isAcceptableOrUnknown(data['osvezeno']!, _osvezenoMeta),
      );
    } else if (isInserting) {
      context.missing(_osvezenoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kljuc};
  @override
  JavniPodaciData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JavniPodaciData(
      kljuc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kljuc'],
      )!,
      ponude: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ponude'],
      )!,
      univerziteti: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}univerziteti'],
      )!,
      osvezeno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}osvezeno'],
      )!,
    );
  }

  @override
  $JavniPodaciTable createAlias(String alias) {
    return $JavniPodaciTable(attachedDatabase, alias);
  }
}

class JavniPodaciData extends DataClass implements Insertable<JavniPodaciData> {
  final String kljuc;
  final String ponude;
  final String univerziteti;
  final DateTime osvezeno;
  const JavniPodaciData({
    required this.kljuc,
    required this.ponude,
    required this.univerziteti,
    required this.osvezeno,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kljuc'] = Variable<String>(kljuc);
    map['ponude'] = Variable<String>(ponude);
    map['univerziteti'] = Variable<String>(univerziteti);
    map['osvezeno'] = Variable<DateTime>(osvezeno);
    return map;
  }

  JavniPodaciCompanion toCompanion(bool nullToAbsent) {
    return JavniPodaciCompanion(
      kljuc: Value(kljuc),
      ponude: Value(ponude),
      univerziteti: Value(univerziteti),
      osvezeno: Value(osvezeno),
    );
  }

  factory JavniPodaciData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JavniPodaciData(
      kljuc: serializer.fromJson<String>(json['kljuc']),
      ponude: serializer.fromJson<String>(json['ponude']),
      univerziteti: serializer.fromJson<String>(json['univerziteti']),
      osvezeno: serializer.fromJson<DateTime>(json['osvezeno']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kljuc': serializer.toJson<String>(kljuc),
      'ponude': serializer.toJson<String>(ponude),
      'univerziteti': serializer.toJson<String>(univerziteti),
      'osvezeno': serializer.toJson<DateTime>(osvezeno),
    };
  }

  JavniPodaciData copyWith({
    String? kljuc,
    String? ponude,
    String? univerziteti,
    DateTime? osvezeno,
  }) => JavniPodaciData(
    kljuc: kljuc ?? this.kljuc,
    ponude: ponude ?? this.ponude,
    univerziteti: univerziteti ?? this.univerziteti,
    osvezeno: osvezeno ?? this.osvezeno,
  );
  JavniPodaciData copyWithCompanion(JavniPodaciCompanion data) {
    return JavniPodaciData(
      kljuc: data.kljuc.present ? data.kljuc.value : this.kljuc,
      ponude: data.ponude.present ? data.ponude.value : this.ponude,
      univerziteti: data.univerziteti.present
          ? data.univerziteti.value
          : this.univerziteti,
      osvezeno: data.osvezeno.present ? data.osvezeno.value : this.osvezeno,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JavniPodaciData(')
          ..write('kljuc: $kljuc, ')
          ..write('ponude: $ponude, ')
          ..write('univerziteti: $univerziteti, ')
          ..write('osvezeno: $osvezeno')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kljuc, ponude, univerziteti, osvezeno);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JavniPodaciData &&
          other.kljuc == this.kljuc &&
          other.ponude == this.ponude &&
          other.univerziteti == this.univerziteti &&
          other.osvezeno == this.osvezeno);
}

class JavniPodaciCompanion extends UpdateCompanion<JavniPodaciData> {
  final Value<String> kljuc;
  final Value<String> ponude;
  final Value<String> univerziteti;
  final Value<DateTime> osvezeno;
  final Value<int> rowid;
  const JavniPodaciCompanion({
    this.kljuc = const Value.absent(),
    this.ponude = const Value.absent(),
    this.univerziteti = const Value.absent(),
    this.osvezeno = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JavniPodaciCompanion.insert({
    required String kljuc,
    required String ponude,
    required String univerziteti,
    required DateTime osvezeno,
    this.rowid = const Value.absent(),
  }) : kljuc = Value(kljuc),
       ponude = Value(ponude),
       univerziteti = Value(univerziteti),
       osvezeno = Value(osvezeno);
  static Insertable<JavniPodaciData> custom({
    Expression<String>? kljuc,
    Expression<String>? ponude,
    Expression<String>? univerziteti,
    Expression<DateTime>? osvezeno,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kljuc != null) 'kljuc': kljuc,
      if (ponude != null) 'ponude': ponude,
      if (univerziteti != null) 'univerziteti': univerziteti,
      if (osvezeno != null) 'osvezeno': osvezeno,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JavniPodaciCompanion copyWith({
    Value<String>? kljuc,
    Value<String>? ponude,
    Value<String>? univerziteti,
    Value<DateTime>? osvezeno,
    Value<int>? rowid,
  }) {
    return JavniPodaciCompanion(
      kljuc: kljuc ?? this.kljuc,
      ponude: ponude ?? this.ponude,
      univerziteti: univerziteti ?? this.univerziteti,
      osvezeno: osvezeno ?? this.osvezeno,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kljuc.present) {
      map['kljuc'] = Variable<String>(kljuc.value);
    }
    if (ponude.present) {
      map['ponude'] = Variable<String>(ponude.value);
    }
    if (univerziteti.present) {
      map['univerziteti'] = Variable<String>(univerziteti.value);
    }
    if (osvezeno.present) {
      map['osvezeno'] = Variable<DateTime>(osvezeno.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JavniPodaciCompanion(')
          ..write('kljuc: $kljuc, ')
          ..write('ponude: $ponude, ')
          ..write('univerziteti: $univerziteti, ')
          ..write('osvezeno: $osvezeno, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PodaciStudentaTable extends PodaciStudenta
    with TableInfo<$PodaciStudentaTable, PodaciStudentaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PodaciStudentaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idStudentaMeta = const VerificationMeta(
    'idStudenta',
  );
  @override
  late final GeneratedColumn<String> idStudenta = GeneratedColumn<String>(
    'id_studenta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentMeta = const VerificationMeta(
    'student',
  );
  @override
  late final GeneratedColumn<String> student = GeneratedColumn<String>(
    'student',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sacuvaneMeta = const VerificationMeta(
    'sacuvane',
  );
  @override
  late final GeneratedColumn<String> sacuvane = GeneratedColumn<String>(
    'sacuvane',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _osvezenoMeta = const VerificationMeta(
    'osvezeno',
  );
  @override
  late final GeneratedColumn<DateTime> osvezeno = GeneratedColumn<DateTime>(
    'osvezeno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idStudenta,
    student,
    sacuvane,
    osvezeno,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'podaci_studenta';
  @override
  VerificationContext validateIntegrity(
    Insertable<PodaciStudentaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_studenta')) {
      context.handle(
        _idStudentaMeta,
        idStudenta.isAcceptableOrUnknown(data['id_studenta']!, _idStudentaMeta),
      );
    } else if (isInserting) {
      context.missing(_idStudentaMeta);
    }
    if (data.containsKey('student')) {
      context.handle(
        _studentMeta,
        student.isAcceptableOrUnknown(data['student']!, _studentMeta),
      );
    } else if (isInserting) {
      context.missing(_studentMeta);
    }
    if (data.containsKey('sacuvane')) {
      context.handle(
        _sacuvaneMeta,
        sacuvane.isAcceptableOrUnknown(data['sacuvane']!, _sacuvaneMeta),
      );
    } else if (isInserting) {
      context.missing(_sacuvaneMeta);
    }
    if (data.containsKey('osvezeno')) {
      context.handle(
        _osvezenoMeta,
        osvezeno.isAcceptableOrUnknown(data['osvezeno']!, _osvezenoMeta),
      );
    } else if (isInserting) {
      context.missing(_osvezenoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idStudenta};
  @override
  PodaciStudentaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PodaciStudentaData(
      idStudenta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_studenta'],
      )!,
      student: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student'],
      )!,
      sacuvane: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sacuvane'],
      )!,
      osvezeno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}osvezeno'],
      )!,
    );
  }

  @override
  $PodaciStudentaTable createAlias(String alias) {
    return $PodaciStudentaTable(attachedDatabase, alias);
  }
}

class PodaciStudentaData extends DataClass
    implements Insertable<PodaciStudentaData> {
  final String idStudenta;
  final String student;
  final String sacuvane;
  final DateTime osvezeno;
  const PodaciStudentaData({
    required this.idStudenta,
    required this.student,
    required this.sacuvane,
    required this.osvezeno,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id_studenta'] = Variable<String>(idStudenta);
    map['student'] = Variable<String>(student);
    map['sacuvane'] = Variable<String>(sacuvane);
    map['osvezeno'] = Variable<DateTime>(osvezeno);
    return map;
  }

  PodaciStudentaCompanion toCompanion(bool nullToAbsent) {
    return PodaciStudentaCompanion(
      idStudenta: Value(idStudenta),
      student: Value(student),
      sacuvane: Value(sacuvane),
      osvezeno: Value(osvezeno),
    );
  }

  factory PodaciStudentaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PodaciStudentaData(
      idStudenta: serializer.fromJson<String>(json['idStudenta']),
      student: serializer.fromJson<String>(json['student']),
      sacuvane: serializer.fromJson<String>(json['sacuvane']),
      osvezeno: serializer.fromJson<DateTime>(json['osvezeno']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idStudenta': serializer.toJson<String>(idStudenta),
      'student': serializer.toJson<String>(student),
      'sacuvane': serializer.toJson<String>(sacuvane),
      'osvezeno': serializer.toJson<DateTime>(osvezeno),
    };
  }

  PodaciStudentaData copyWith({
    String? idStudenta,
    String? student,
    String? sacuvane,
    DateTime? osvezeno,
  }) => PodaciStudentaData(
    idStudenta: idStudenta ?? this.idStudenta,
    student: student ?? this.student,
    sacuvane: sacuvane ?? this.sacuvane,
    osvezeno: osvezeno ?? this.osvezeno,
  );
  PodaciStudentaData copyWithCompanion(PodaciStudentaCompanion data) {
    return PodaciStudentaData(
      idStudenta: data.idStudenta.present
          ? data.idStudenta.value
          : this.idStudenta,
      student: data.student.present ? data.student.value : this.student,
      sacuvane: data.sacuvane.present ? data.sacuvane.value : this.sacuvane,
      osvezeno: data.osvezeno.present ? data.osvezeno.value : this.osvezeno,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PodaciStudentaData(')
          ..write('idStudenta: $idStudenta, ')
          ..write('student: $student, ')
          ..write('sacuvane: $sacuvane, ')
          ..write('osvezeno: $osvezeno')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(idStudenta, student, sacuvane, osvezeno);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PodaciStudentaData &&
          other.idStudenta == this.idStudenta &&
          other.student == this.student &&
          other.sacuvane == this.sacuvane &&
          other.osvezeno == this.osvezeno);
}

class PodaciStudentaCompanion extends UpdateCompanion<PodaciStudentaData> {
  final Value<String> idStudenta;
  final Value<String> student;
  final Value<String> sacuvane;
  final Value<DateTime> osvezeno;
  final Value<int> rowid;
  const PodaciStudentaCompanion({
    this.idStudenta = const Value.absent(),
    this.student = const Value.absent(),
    this.sacuvane = const Value.absent(),
    this.osvezeno = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PodaciStudentaCompanion.insert({
    required String idStudenta,
    required String student,
    required String sacuvane,
    required DateTime osvezeno,
    this.rowid = const Value.absent(),
  }) : idStudenta = Value(idStudenta),
       student = Value(student),
       sacuvane = Value(sacuvane),
       osvezeno = Value(osvezeno);
  static Insertable<PodaciStudentaData> custom({
    Expression<String>? idStudenta,
    Expression<String>? student,
    Expression<String>? sacuvane,
    Expression<DateTime>? osvezeno,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idStudenta != null) 'id_studenta': idStudenta,
      if (student != null) 'student': student,
      if (sacuvane != null) 'sacuvane': sacuvane,
      if (osvezeno != null) 'osvezeno': osvezeno,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PodaciStudentaCompanion copyWith({
    Value<String>? idStudenta,
    Value<String>? student,
    Value<String>? sacuvane,
    Value<DateTime>? osvezeno,
    Value<int>? rowid,
  }) {
    return PodaciStudentaCompanion(
      idStudenta: idStudenta ?? this.idStudenta,
      student: student ?? this.student,
      sacuvane: sacuvane ?? this.sacuvane,
      osvezeno: osvezeno ?? this.osvezeno,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idStudenta.present) {
      map['id_studenta'] = Variable<String>(idStudenta.value);
    }
    if (student.present) {
      map['student'] = Variable<String>(student.value);
    }
    if (sacuvane.present) {
      map['sacuvane'] = Variable<String>(sacuvane.value);
    }
    if (osvezeno.present) {
      map['osvezeno'] = Variable<DateTime>(osvezeno.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PodaciStudentaCompanion(')
          ..write('idStudenta: $idStudenta, ')
          ..write('student: $student, ')
          ..write('sacuvane: $sacuvane, ')
          ..write('osvezeno: $osvezeno, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SacuvanePrijaveTable extends SacuvanePrijave
    with TableInfo<$SacuvanePrijaveTable, SacuvanePrijaveData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SacuvanePrijaveTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idStudentaMeta = const VerificationMeta(
    'idStudenta',
  );
  @override
  late final GeneratedColumn<String> idStudenta = GeneratedColumn<String>(
    'id_studenta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sadrzajMeta = const VerificationMeta(
    'sadrzaj',
  );
  @override
  late final GeneratedColumn<String> sadrzaj = GeneratedColumn<String>(
    'sadrzaj',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, idStudenta, sadrzaj];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sacuvane_prijave';
  @override
  VerificationContext validateIntegrity(
    Insertable<SacuvanePrijaveData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('id_studenta')) {
      context.handle(
        _idStudentaMeta,
        idStudenta.isAcceptableOrUnknown(data['id_studenta']!, _idStudentaMeta),
      );
    } else if (isInserting) {
      context.missing(_idStudentaMeta);
    }
    if (data.containsKey('sadrzaj')) {
      context.handle(
        _sadrzajMeta,
        sadrzaj.isAcceptableOrUnknown(data['sadrzaj']!, _sadrzajMeta),
      );
    } else if (isInserting) {
      context.missing(_sadrzajMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SacuvanePrijaveData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SacuvanePrijaveData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      idStudenta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_studenta'],
      )!,
      sadrzaj: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sadrzaj'],
      )!,
    );
  }

  @override
  $SacuvanePrijaveTable createAlias(String alias) {
    return $SacuvanePrijaveTable(attachedDatabase, alias);
  }
}

class SacuvanePrijaveData extends DataClass
    implements Insertable<SacuvanePrijaveData> {
  final String id;
  final String idStudenta;
  final String sadrzaj;
  const SacuvanePrijaveData({
    required this.id,
    required this.idStudenta,
    required this.sadrzaj,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['id_studenta'] = Variable<String>(idStudenta);
    map['sadrzaj'] = Variable<String>(sadrzaj);
    return map;
  }

  SacuvanePrijaveCompanion toCompanion(bool nullToAbsent) {
    return SacuvanePrijaveCompanion(
      id: Value(id),
      idStudenta: Value(idStudenta),
      sadrzaj: Value(sadrzaj),
    );
  }

  factory SacuvanePrijaveData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SacuvanePrijaveData(
      id: serializer.fromJson<String>(json['id']),
      idStudenta: serializer.fromJson<String>(json['idStudenta']),
      sadrzaj: serializer.fromJson<String>(json['sadrzaj']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idStudenta': serializer.toJson<String>(idStudenta),
      'sadrzaj': serializer.toJson<String>(sadrzaj),
    };
  }

  SacuvanePrijaveData copyWith({
    String? id,
    String? idStudenta,
    String? sadrzaj,
  }) => SacuvanePrijaveData(
    id: id ?? this.id,
    idStudenta: idStudenta ?? this.idStudenta,
    sadrzaj: sadrzaj ?? this.sadrzaj,
  );
  SacuvanePrijaveData copyWithCompanion(SacuvanePrijaveCompanion data) {
    return SacuvanePrijaveData(
      id: data.id.present ? data.id.value : this.id,
      idStudenta: data.idStudenta.present
          ? data.idStudenta.value
          : this.idStudenta,
      sadrzaj: data.sadrzaj.present ? data.sadrzaj.value : this.sadrzaj,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SacuvanePrijaveData(')
          ..write('id: $id, ')
          ..write('idStudenta: $idStudenta, ')
          ..write('sadrzaj: $sadrzaj')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idStudenta, sadrzaj);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SacuvanePrijaveData &&
          other.id == this.id &&
          other.idStudenta == this.idStudenta &&
          other.sadrzaj == this.sadrzaj);
}

class SacuvanePrijaveCompanion extends UpdateCompanion<SacuvanePrijaveData> {
  final Value<String> id;
  final Value<String> idStudenta;
  final Value<String> sadrzaj;
  final Value<int> rowid;
  const SacuvanePrijaveCompanion({
    this.id = const Value.absent(),
    this.idStudenta = const Value.absent(),
    this.sadrzaj = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SacuvanePrijaveCompanion.insert({
    required String id,
    required String idStudenta,
    required String sadrzaj,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idStudenta = Value(idStudenta),
       sadrzaj = Value(sadrzaj);
  static Insertable<SacuvanePrijaveData> custom({
    Expression<String>? id,
    Expression<String>? idStudenta,
    Expression<String>? sadrzaj,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idStudenta != null) 'id_studenta': idStudenta,
      if (sadrzaj != null) 'sadrzaj': sadrzaj,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SacuvanePrijaveCompanion copyWith({
    Value<String>? id,
    Value<String>? idStudenta,
    Value<String>? sadrzaj,
    Value<int>? rowid,
  }) {
    return SacuvanePrijaveCompanion(
      id: id ?? this.id,
      idStudenta: idStudenta ?? this.idStudenta,
      sadrzaj: sadrzaj ?? this.sadrzaj,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idStudenta.present) {
      map['id_studenta'] = Variable<String>(idStudenta.value);
    }
    if (sadrzaj.present) {
      map['sadrzaj'] = Variable<String>(sadrzaj.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SacuvanePrijaveCompanion(')
          ..write('id: $id, ')
          ..write('idStudenta: $idStudenta, ')
          ..write('sadrzaj: $sadrzaj, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrijavljeniKorisnikTable extends PrijavljeniKorisnik
    with TableInfo<$PrijavljeniKorisnikTable, PrijavljeniKorisnikData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrijavljeniKorisnikTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sadrzajMeta = const VerificationMeta(
    'sadrzaj',
  );
  @override
  late final GeneratedColumn<String> sadrzaj = GeneratedColumn<String>(
    'sadrzaj',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sadrzaj];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prijavljeni_korisnik';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrijavljeniKorisnikData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sadrzaj')) {
      context.handle(
        _sadrzajMeta,
        sadrzaj.isAcceptableOrUnknown(data['sadrzaj']!, _sadrzajMeta),
      );
    } else if (isInserting) {
      context.missing(_sadrzajMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrijavljeniKorisnikData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrijavljeniKorisnikData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sadrzaj: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sadrzaj'],
      )!,
    );
  }

  @override
  $PrijavljeniKorisnikTable createAlias(String alias) {
    return $PrijavljeniKorisnikTable(attachedDatabase, alias);
  }
}

class PrijavljeniKorisnikData extends DataClass
    implements Insertable<PrijavljeniKorisnikData> {
  final String id;
  final String sadrzaj;
  const PrijavljeniKorisnikData({required this.id, required this.sadrzaj});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sadrzaj'] = Variable<String>(sadrzaj);
    return map;
  }

  PrijavljeniKorisnikCompanion toCompanion(bool nullToAbsent) {
    return PrijavljeniKorisnikCompanion(id: Value(id), sadrzaj: Value(sadrzaj));
  }

  factory PrijavljeniKorisnikData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrijavljeniKorisnikData(
      id: serializer.fromJson<String>(json['id']),
      sadrzaj: serializer.fromJson<String>(json['sadrzaj']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sadrzaj': serializer.toJson<String>(sadrzaj),
    };
  }

  PrijavljeniKorisnikData copyWith({String? id, String? sadrzaj}) =>
      PrijavljeniKorisnikData(
        id: id ?? this.id,
        sadrzaj: sadrzaj ?? this.sadrzaj,
      );
  PrijavljeniKorisnikData copyWithCompanion(PrijavljeniKorisnikCompanion data) {
    return PrijavljeniKorisnikData(
      id: data.id.present ? data.id.value : this.id,
      sadrzaj: data.sadrzaj.present ? data.sadrzaj.value : this.sadrzaj,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrijavljeniKorisnikData(')
          ..write('id: $id, ')
          ..write('sadrzaj: $sadrzaj')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sadrzaj);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrijavljeniKorisnikData &&
          other.id == this.id &&
          other.sadrzaj == this.sadrzaj);
}

class PrijavljeniKorisnikCompanion
    extends UpdateCompanion<PrijavljeniKorisnikData> {
  final Value<String> id;
  final Value<String> sadrzaj;
  final Value<int> rowid;
  const PrijavljeniKorisnikCompanion({
    this.id = const Value.absent(),
    this.sadrzaj = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrijavljeniKorisnikCompanion.insert({
    required String id,
    required String sadrzaj,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sadrzaj = Value(sadrzaj);
  static Insertable<PrijavljeniKorisnikData> custom({
    Expression<String>? id,
    Expression<String>? sadrzaj,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sadrzaj != null) 'sadrzaj': sadrzaj,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrijavljeniKorisnikCompanion copyWith({
    Value<String>? id,
    Value<String>? sadrzaj,
    Value<int>? rowid,
  }) {
    return PrijavljeniKorisnikCompanion(
      id: id ?? this.id,
      sadrzaj: sadrzaj ?? this.sadrzaj,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sadrzaj.present) {
      map['sadrzaj'] = Variable<String>(sadrzaj.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrijavljeniKorisnikCompanion(')
          ..write('id: $id, ')
          ..write('sadrzaj: $sadrzaj, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RedOperacijaTable extends RedOperacija
    with TableInfo<$RedOperacijaTable, RedOperacijaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RedOperacijaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kljucMeta = const VerificationMeta('kljuc');
  @override
  late final GeneratedColumn<String> kljuc = GeneratedColumn<String>(
    'kljuc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _idKorisnikaMeta = const VerificationMeta(
    'idKorisnika',
  );
  @override
  late final GeneratedColumn<String> idKorisnika = GeneratedColumn<String>(
    'id_korisnika',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idPrijaveMeta = const VerificationMeta(
    'idPrijave',
  );
  @override
  late final GeneratedColumn<String> idPrijave = GeneratedColumn<String>(
    'id_prijave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operacijaMeta = const VerificationMeta(
    'operacija',
  );
  @override
  late final GeneratedColumn<String> operacija = GeneratedColumn<String>(
    'operacija',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemMeta = const VerificationMeta(
    'problem',
  );
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _napravljenaMeta = const VerificationMeta(
    'napravljena',
  );
  @override
  late final GeneratedColumn<DateTime> napravljena = GeneratedColumn<DateTime>(
    'napravljena',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kljuc,
    idKorisnika,
    idPrijave,
    operacija,
    problem,
    napravljena,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'red_operacija';
  @override
  VerificationContext validateIntegrity(
    Insertable<RedOperacijaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kljuc')) {
      context.handle(
        _kljucMeta,
        kljuc.isAcceptableOrUnknown(data['kljuc']!, _kljucMeta),
      );
    } else if (isInserting) {
      context.missing(_kljucMeta);
    }
    if (data.containsKey('id_korisnika')) {
      context.handle(
        _idKorisnikaMeta,
        idKorisnika.isAcceptableOrUnknown(
          data['id_korisnika']!,
          _idKorisnikaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idKorisnikaMeta);
    }
    if (data.containsKey('id_prijave')) {
      context.handle(
        _idPrijaveMeta,
        idPrijave.isAcceptableOrUnknown(data['id_prijave']!, _idPrijaveMeta),
      );
    } else if (isInserting) {
      context.missing(_idPrijaveMeta);
    }
    if (data.containsKey('operacija')) {
      context.handle(
        _operacijaMeta,
        operacija.isAcceptableOrUnknown(data['operacija']!, _operacijaMeta),
      );
    } else if (isInserting) {
      context.missing(_operacijaMeta);
    }
    if (data.containsKey('problem')) {
      context.handle(
        _problemMeta,
        problem.isAcceptableOrUnknown(data['problem']!, _problemMeta),
      );
    }
    if (data.containsKey('napravljena')) {
      context.handle(
        _napravljenaMeta,
        napravljena.isAcceptableOrUnknown(
          data['napravljena']!,
          _napravljenaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_napravljenaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RedOperacijaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RedOperacijaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kljuc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kljuc'],
      )!,
      idKorisnika: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_korisnika'],
      )!,
      idPrijave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_prijave'],
      )!,
      operacija: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operacija'],
      )!,
      problem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problem'],
      ),
      napravljena: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}napravljena'],
      )!,
    );
  }

  @override
  $RedOperacijaTable createAlias(String alias) {
    return $RedOperacijaTable(attachedDatabase, alias);
  }
}

class RedOperacijaData extends DataClass
    implements Insertable<RedOperacijaData> {
  final int id;
  final String kljuc;
  final String idKorisnika;
  final String idPrijave;
  final String operacija;
  final String? problem;
  final DateTime napravljena;
  const RedOperacijaData({
    required this.id,
    required this.kljuc,
    required this.idKorisnika,
    required this.idPrijave,
    required this.operacija,
    this.problem,
    required this.napravljena,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kljuc'] = Variable<String>(kljuc);
    map['id_korisnika'] = Variable<String>(idKorisnika);
    map['id_prijave'] = Variable<String>(idPrijave);
    map['operacija'] = Variable<String>(operacija);
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    map['napravljena'] = Variable<DateTime>(napravljena);
    return map;
  }

  RedOperacijaCompanion toCompanion(bool nullToAbsent) {
    return RedOperacijaCompanion(
      id: Value(id),
      kljuc: Value(kljuc),
      idKorisnika: Value(idKorisnika),
      idPrijave: Value(idPrijave),
      operacija: Value(operacija),
      problem: problem == null && nullToAbsent
          ? const Value.absent()
          : Value(problem),
      napravljena: Value(napravljena),
    );
  }

  factory RedOperacijaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RedOperacijaData(
      id: serializer.fromJson<int>(json['id']),
      kljuc: serializer.fromJson<String>(json['kljuc']),
      idKorisnika: serializer.fromJson<String>(json['idKorisnika']),
      idPrijave: serializer.fromJson<String>(json['idPrijave']),
      operacija: serializer.fromJson<String>(json['operacija']),
      problem: serializer.fromJson<String?>(json['problem']),
      napravljena: serializer.fromJson<DateTime>(json['napravljena']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kljuc': serializer.toJson<String>(kljuc),
      'idKorisnika': serializer.toJson<String>(idKorisnika),
      'idPrijave': serializer.toJson<String>(idPrijave),
      'operacija': serializer.toJson<String>(operacija),
      'problem': serializer.toJson<String?>(problem),
      'napravljena': serializer.toJson<DateTime>(napravljena),
    };
  }

  RedOperacijaData copyWith({
    int? id,
    String? kljuc,
    String? idKorisnika,
    String? idPrijave,
    String? operacija,
    Value<String?> problem = const Value.absent(),
    DateTime? napravljena,
  }) => RedOperacijaData(
    id: id ?? this.id,
    kljuc: kljuc ?? this.kljuc,
    idKorisnika: idKorisnika ?? this.idKorisnika,
    idPrijave: idPrijave ?? this.idPrijave,
    operacija: operacija ?? this.operacija,
    problem: problem.present ? problem.value : this.problem,
    napravljena: napravljena ?? this.napravljena,
  );
  RedOperacijaData copyWithCompanion(RedOperacijaCompanion data) {
    return RedOperacijaData(
      id: data.id.present ? data.id.value : this.id,
      kljuc: data.kljuc.present ? data.kljuc.value : this.kljuc,
      idKorisnika: data.idKorisnika.present
          ? data.idKorisnika.value
          : this.idKorisnika,
      idPrijave: data.idPrijave.present ? data.idPrijave.value : this.idPrijave,
      operacija: data.operacija.present ? data.operacija.value : this.operacija,
      problem: data.problem.present ? data.problem.value : this.problem,
      napravljena: data.napravljena.present
          ? data.napravljena.value
          : this.napravljena,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RedOperacijaData(')
          ..write('id: $id, ')
          ..write('kljuc: $kljuc, ')
          ..write('idKorisnika: $idKorisnika, ')
          ..write('idPrijave: $idPrijave, ')
          ..write('operacija: $operacija, ')
          ..write('problem: $problem, ')
          ..write('napravljena: $napravljena')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kljuc,
    idKorisnika,
    idPrijave,
    operacija,
    problem,
    napravljena,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RedOperacijaData &&
          other.id == this.id &&
          other.kljuc == this.kljuc &&
          other.idKorisnika == this.idKorisnika &&
          other.idPrijave == this.idPrijave &&
          other.operacija == this.operacija &&
          other.problem == this.problem &&
          other.napravljena == this.napravljena);
}

class RedOperacijaCompanion extends UpdateCompanion<RedOperacijaData> {
  final Value<int> id;
  final Value<String> kljuc;
  final Value<String> idKorisnika;
  final Value<String> idPrijave;
  final Value<String> operacija;
  final Value<String?> problem;
  final Value<DateTime> napravljena;
  const RedOperacijaCompanion({
    this.id = const Value.absent(),
    this.kljuc = const Value.absent(),
    this.idKorisnika = const Value.absent(),
    this.idPrijave = const Value.absent(),
    this.operacija = const Value.absent(),
    this.problem = const Value.absent(),
    this.napravljena = const Value.absent(),
  });
  RedOperacijaCompanion.insert({
    this.id = const Value.absent(),
    required String kljuc,
    required String idKorisnika,
    required String idPrijave,
    required String operacija,
    this.problem = const Value.absent(),
    required DateTime napravljena,
  }) : kljuc = Value(kljuc),
       idKorisnika = Value(idKorisnika),
       idPrijave = Value(idPrijave),
       operacija = Value(operacija),
       napravljena = Value(napravljena);
  static Insertable<RedOperacijaData> custom({
    Expression<int>? id,
    Expression<String>? kljuc,
    Expression<String>? idKorisnika,
    Expression<String>? idPrijave,
    Expression<String>? operacija,
    Expression<String>? problem,
    Expression<DateTime>? napravljena,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kljuc != null) 'kljuc': kljuc,
      if (idKorisnika != null) 'id_korisnika': idKorisnika,
      if (idPrijave != null) 'id_prijave': idPrijave,
      if (operacija != null) 'operacija': operacija,
      if (problem != null) 'problem': problem,
      if (napravljena != null) 'napravljena': napravljena,
    });
  }

  RedOperacijaCompanion copyWith({
    Value<int>? id,
    Value<String>? kljuc,
    Value<String>? idKorisnika,
    Value<String>? idPrijave,
    Value<String>? operacija,
    Value<String?>? problem,
    Value<DateTime>? napravljena,
  }) {
    return RedOperacijaCompanion(
      id: id ?? this.id,
      kljuc: kljuc ?? this.kljuc,
      idKorisnika: idKorisnika ?? this.idKorisnika,
      idPrijave: idPrijave ?? this.idPrijave,
      operacija: operacija ?? this.operacija,
      problem: problem ?? this.problem,
      napravljena: napravljena ?? this.napravljena,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kljuc.present) {
      map['kljuc'] = Variable<String>(kljuc.value);
    }
    if (idKorisnika.present) {
      map['id_korisnika'] = Variable<String>(idKorisnika.value);
    }
    if (idPrijave.present) {
      map['id_prijave'] = Variable<String>(idPrijave.value);
    }
    if (operacija.present) {
      map['operacija'] = Variable<String>(operacija.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    if (napravljena.present) {
      map['napravljena'] = Variable<DateTime>(napravljena.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RedOperacijaCompanion(')
          ..write('id: $id, ')
          ..write('kljuc: $kljuc, ')
          ..write('idKorisnika: $idKorisnika, ')
          ..write('idPrijave: $idPrijave, ')
          ..write('operacija: $operacija, ')
          ..write('problem: $problem, ')
          ..write('napravljena: $napravljena')
          ..write(')'))
        .toString();
  }
}

abstract class _$LokalnaBaza extends GeneratedDatabase {
  _$LokalnaBaza(QueryExecutor e) : super(e);
  $LokalnaBazaManager get managers => $LokalnaBazaManager(this);
  late final $JavniPodaciTable javniPodaci = $JavniPodaciTable(this);
  late final $PodaciStudentaTable podaciStudenta = $PodaciStudentaTable(this);
  late final $SacuvanePrijaveTable sacuvanePrijave = $SacuvanePrijaveTable(
    this,
  );
  late final $PrijavljeniKorisnikTable prijavljeniKorisnik =
      $PrijavljeniKorisnikTable(this);
  late final $RedOperacijaTable redOperacija = $RedOperacijaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    javniPodaci,
    podaciStudenta,
    sacuvanePrijave,
    prijavljeniKorisnik,
    redOperacija,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$JavniPodaciTableCreateCompanionBuilder =
    JavniPodaciCompanion Function({
      required String kljuc,
      required String ponude,
      required String univerziteti,
      required DateTime osvezeno,
      Value<int> rowid,
    });
typedef $$JavniPodaciTableUpdateCompanionBuilder =
    JavniPodaciCompanion Function({
      Value<String> kljuc,
      Value<String> ponude,
      Value<String> univerziteti,
      Value<DateTime> osvezeno,
      Value<int> rowid,
    });

class $$JavniPodaciTableFilterComposer
    extends Composer<_$LokalnaBaza, $JavniPodaciTable> {
  $$JavniPodaciTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kljuc => $composableBuilder(
    column: $table.kljuc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ponude => $composableBuilder(
    column: $table.ponude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get univerziteti => $composableBuilder(
    column: $table.univerziteti,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get osvezeno => $composableBuilder(
    column: $table.osvezeno,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JavniPodaciTableOrderingComposer
    extends Composer<_$LokalnaBaza, $JavniPodaciTable> {
  $$JavniPodaciTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kljuc => $composableBuilder(
    column: $table.kljuc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ponude => $composableBuilder(
    column: $table.ponude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get univerziteti => $composableBuilder(
    column: $table.univerziteti,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get osvezeno => $composableBuilder(
    column: $table.osvezeno,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JavniPodaciTableAnnotationComposer
    extends Composer<_$LokalnaBaza, $JavniPodaciTable> {
  $$JavniPodaciTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kljuc =>
      $composableBuilder(column: $table.kljuc, builder: (column) => column);

  GeneratedColumn<String> get ponude =>
      $composableBuilder(column: $table.ponude, builder: (column) => column);

  GeneratedColumn<String> get univerziteti => $composableBuilder(
    column: $table.univerziteti,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get osvezeno =>
      $composableBuilder(column: $table.osvezeno, builder: (column) => column);
}

class $$JavniPodaciTableTableManager
    extends
        RootTableManager<
          _$LokalnaBaza,
          $JavniPodaciTable,
          JavniPodaciData,
          $$JavniPodaciTableFilterComposer,
          $$JavniPodaciTableOrderingComposer,
          $$JavniPodaciTableAnnotationComposer,
          $$JavniPodaciTableCreateCompanionBuilder,
          $$JavniPodaciTableUpdateCompanionBuilder,
          (
            JavniPodaciData,
            BaseReferences<_$LokalnaBaza, $JavniPodaciTable, JavniPodaciData>,
          ),
          JavniPodaciData,
          PrefetchHooks Function()
        > {
  $$JavniPodaciTableTableManager(_$LokalnaBaza db, $JavniPodaciTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JavniPodaciTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JavniPodaciTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JavniPodaciTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kljuc = const Value.absent(),
                Value<String> ponude = const Value.absent(),
                Value<String> univerziteti = const Value.absent(),
                Value<DateTime> osvezeno = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JavniPodaciCompanion(
                kljuc: kljuc,
                ponude: ponude,
                univerziteti: univerziteti,
                osvezeno: osvezeno,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kljuc,
                required String ponude,
                required String univerziteti,
                required DateTime osvezeno,
                Value<int> rowid = const Value.absent(),
              }) => JavniPodaciCompanion.insert(
                kljuc: kljuc,
                ponude: ponude,
                univerziteti: univerziteti,
                osvezeno: osvezeno,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JavniPodaciTableProcessedTableManager =
    ProcessedTableManager<
      _$LokalnaBaza,
      $JavniPodaciTable,
      JavniPodaciData,
      $$JavniPodaciTableFilterComposer,
      $$JavniPodaciTableOrderingComposer,
      $$JavniPodaciTableAnnotationComposer,
      $$JavniPodaciTableCreateCompanionBuilder,
      $$JavniPodaciTableUpdateCompanionBuilder,
      (
        JavniPodaciData,
        BaseReferences<_$LokalnaBaza, $JavniPodaciTable, JavniPodaciData>,
      ),
      JavniPodaciData,
      PrefetchHooks Function()
    >;
typedef $$PodaciStudentaTableCreateCompanionBuilder =
    PodaciStudentaCompanion Function({
      required String idStudenta,
      required String student,
      required String sacuvane,
      required DateTime osvezeno,
      Value<int> rowid,
    });
typedef $$PodaciStudentaTableUpdateCompanionBuilder =
    PodaciStudentaCompanion Function({
      Value<String> idStudenta,
      Value<String> student,
      Value<String> sacuvane,
      Value<DateTime> osvezeno,
      Value<int> rowid,
    });

class $$PodaciStudentaTableFilterComposer
    extends Composer<_$LokalnaBaza, $PodaciStudentaTable> {
  $$PodaciStudentaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idStudenta => $composableBuilder(
    column: $table.idStudenta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get student => $composableBuilder(
    column: $table.student,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sacuvane => $composableBuilder(
    column: $table.sacuvane,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get osvezeno => $composableBuilder(
    column: $table.osvezeno,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PodaciStudentaTableOrderingComposer
    extends Composer<_$LokalnaBaza, $PodaciStudentaTable> {
  $$PodaciStudentaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idStudenta => $composableBuilder(
    column: $table.idStudenta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get student => $composableBuilder(
    column: $table.student,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sacuvane => $composableBuilder(
    column: $table.sacuvane,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get osvezeno => $composableBuilder(
    column: $table.osvezeno,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PodaciStudentaTableAnnotationComposer
    extends Composer<_$LokalnaBaza, $PodaciStudentaTable> {
  $$PodaciStudentaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idStudenta => $composableBuilder(
    column: $table.idStudenta,
    builder: (column) => column,
  );

  GeneratedColumn<String> get student =>
      $composableBuilder(column: $table.student, builder: (column) => column);

  GeneratedColumn<String> get sacuvane =>
      $composableBuilder(column: $table.sacuvane, builder: (column) => column);

  GeneratedColumn<DateTime> get osvezeno =>
      $composableBuilder(column: $table.osvezeno, builder: (column) => column);
}

class $$PodaciStudentaTableTableManager
    extends
        RootTableManager<
          _$LokalnaBaza,
          $PodaciStudentaTable,
          PodaciStudentaData,
          $$PodaciStudentaTableFilterComposer,
          $$PodaciStudentaTableOrderingComposer,
          $$PodaciStudentaTableAnnotationComposer,
          $$PodaciStudentaTableCreateCompanionBuilder,
          $$PodaciStudentaTableUpdateCompanionBuilder,
          (
            PodaciStudentaData,
            BaseReferences<
              _$LokalnaBaza,
              $PodaciStudentaTable,
              PodaciStudentaData
            >,
          ),
          PodaciStudentaData,
          PrefetchHooks Function()
        > {
  $$PodaciStudentaTableTableManager(
    _$LokalnaBaza db,
    $PodaciStudentaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PodaciStudentaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PodaciStudentaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PodaciStudentaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> idStudenta = const Value.absent(),
                Value<String> student = const Value.absent(),
                Value<String> sacuvane = const Value.absent(),
                Value<DateTime> osvezeno = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PodaciStudentaCompanion(
                idStudenta: idStudenta,
                student: student,
                sacuvane: sacuvane,
                osvezeno: osvezeno,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idStudenta,
                required String student,
                required String sacuvane,
                required DateTime osvezeno,
                Value<int> rowid = const Value.absent(),
              }) => PodaciStudentaCompanion.insert(
                idStudenta: idStudenta,
                student: student,
                sacuvane: sacuvane,
                osvezeno: osvezeno,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PodaciStudentaTableProcessedTableManager =
    ProcessedTableManager<
      _$LokalnaBaza,
      $PodaciStudentaTable,
      PodaciStudentaData,
      $$PodaciStudentaTableFilterComposer,
      $$PodaciStudentaTableOrderingComposer,
      $$PodaciStudentaTableAnnotationComposer,
      $$PodaciStudentaTableCreateCompanionBuilder,
      $$PodaciStudentaTableUpdateCompanionBuilder,
      (
        PodaciStudentaData,
        BaseReferences<_$LokalnaBaza, $PodaciStudentaTable, PodaciStudentaData>,
      ),
      PodaciStudentaData,
      PrefetchHooks Function()
    >;
typedef $$SacuvanePrijaveTableCreateCompanionBuilder =
    SacuvanePrijaveCompanion Function({
      required String id,
      required String idStudenta,
      required String sadrzaj,
      Value<int> rowid,
    });
typedef $$SacuvanePrijaveTableUpdateCompanionBuilder =
    SacuvanePrijaveCompanion Function({
      Value<String> id,
      Value<String> idStudenta,
      Value<String> sadrzaj,
      Value<int> rowid,
    });

class $$SacuvanePrijaveTableFilterComposer
    extends Composer<_$LokalnaBaza, $SacuvanePrijaveTable> {
  $$SacuvanePrijaveTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idStudenta => $composableBuilder(
    column: $table.idStudenta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sadrzaj => $composableBuilder(
    column: $table.sadrzaj,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SacuvanePrijaveTableOrderingComposer
    extends Composer<_$LokalnaBaza, $SacuvanePrijaveTable> {
  $$SacuvanePrijaveTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idStudenta => $composableBuilder(
    column: $table.idStudenta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sadrzaj => $composableBuilder(
    column: $table.sadrzaj,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SacuvanePrijaveTableAnnotationComposer
    extends Composer<_$LokalnaBaza, $SacuvanePrijaveTable> {
  $$SacuvanePrijaveTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idStudenta => $composableBuilder(
    column: $table.idStudenta,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sadrzaj =>
      $composableBuilder(column: $table.sadrzaj, builder: (column) => column);
}

class $$SacuvanePrijaveTableTableManager
    extends
        RootTableManager<
          _$LokalnaBaza,
          $SacuvanePrijaveTable,
          SacuvanePrijaveData,
          $$SacuvanePrijaveTableFilterComposer,
          $$SacuvanePrijaveTableOrderingComposer,
          $$SacuvanePrijaveTableAnnotationComposer,
          $$SacuvanePrijaveTableCreateCompanionBuilder,
          $$SacuvanePrijaveTableUpdateCompanionBuilder,
          (
            SacuvanePrijaveData,
            BaseReferences<
              _$LokalnaBaza,
              $SacuvanePrijaveTable,
              SacuvanePrijaveData
            >,
          ),
          SacuvanePrijaveData,
          PrefetchHooks Function()
        > {
  $$SacuvanePrijaveTableTableManager(
    _$LokalnaBaza db,
    $SacuvanePrijaveTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SacuvanePrijaveTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SacuvanePrijaveTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SacuvanePrijaveTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> idStudenta = const Value.absent(),
                Value<String> sadrzaj = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SacuvanePrijaveCompanion(
                id: id,
                idStudenta: idStudenta,
                sadrzaj: sadrzaj,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String idStudenta,
                required String sadrzaj,
                Value<int> rowid = const Value.absent(),
              }) => SacuvanePrijaveCompanion.insert(
                id: id,
                idStudenta: idStudenta,
                sadrzaj: sadrzaj,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SacuvanePrijaveTableProcessedTableManager =
    ProcessedTableManager<
      _$LokalnaBaza,
      $SacuvanePrijaveTable,
      SacuvanePrijaveData,
      $$SacuvanePrijaveTableFilterComposer,
      $$SacuvanePrijaveTableOrderingComposer,
      $$SacuvanePrijaveTableAnnotationComposer,
      $$SacuvanePrijaveTableCreateCompanionBuilder,
      $$SacuvanePrijaveTableUpdateCompanionBuilder,
      (
        SacuvanePrijaveData,
        BaseReferences<
          _$LokalnaBaza,
          $SacuvanePrijaveTable,
          SacuvanePrijaveData
        >,
      ),
      SacuvanePrijaveData,
      PrefetchHooks Function()
    >;
typedef $$PrijavljeniKorisnikTableCreateCompanionBuilder =
    PrijavljeniKorisnikCompanion Function({
      required String id,
      required String sadrzaj,
      Value<int> rowid,
    });
typedef $$PrijavljeniKorisnikTableUpdateCompanionBuilder =
    PrijavljeniKorisnikCompanion Function({
      Value<String> id,
      Value<String> sadrzaj,
      Value<int> rowid,
    });

class $$PrijavljeniKorisnikTableFilterComposer
    extends Composer<_$LokalnaBaza, $PrijavljeniKorisnikTable> {
  $$PrijavljeniKorisnikTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sadrzaj => $composableBuilder(
    column: $table.sadrzaj,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrijavljeniKorisnikTableOrderingComposer
    extends Composer<_$LokalnaBaza, $PrijavljeniKorisnikTable> {
  $$PrijavljeniKorisnikTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sadrzaj => $composableBuilder(
    column: $table.sadrzaj,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrijavljeniKorisnikTableAnnotationComposer
    extends Composer<_$LokalnaBaza, $PrijavljeniKorisnikTable> {
  $$PrijavljeniKorisnikTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sadrzaj =>
      $composableBuilder(column: $table.sadrzaj, builder: (column) => column);
}

class $$PrijavljeniKorisnikTableTableManager
    extends
        RootTableManager<
          _$LokalnaBaza,
          $PrijavljeniKorisnikTable,
          PrijavljeniKorisnikData,
          $$PrijavljeniKorisnikTableFilterComposer,
          $$PrijavljeniKorisnikTableOrderingComposer,
          $$PrijavljeniKorisnikTableAnnotationComposer,
          $$PrijavljeniKorisnikTableCreateCompanionBuilder,
          $$PrijavljeniKorisnikTableUpdateCompanionBuilder,
          (
            PrijavljeniKorisnikData,
            BaseReferences<
              _$LokalnaBaza,
              $PrijavljeniKorisnikTable,
              PrijavljeniKorisnikData
            >,
          ),
          PrijavljeniKorisnikData,
          PrefetchHooks Function()
        > {
  $$PrijavljeniKorisnikTableTableManager(
    _$LokalnaBaza db,
    $PrijavljeniKorisnikTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrijavljeniKorisnikTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrijavljeniKorisnikTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PrijavljeniKorisnikTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sadrzaj = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrijavljeniKorisnikCompanion(
                id: id,
                sadrzaj: sadrzaj,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sadrzaj,
                Value<int> rowid = const Value.absent(),
              }) => PrijavljeniKorisnikCompanion.insert(
                id: id,
                sadrzaj: sadrzaj,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrijavljeniKorisnikTableProcessedTableManager =
    ProcessedTableManager<
      _$LokalnaBaza,
      $PrijavljeniKorisnikTable,
      PrijavljeniKorisnikData,
      $$PrijavljeniKorisnikTableFilterComposer,
      $$PrijavljeniKorisnikTableOrderingComposer,
      $$PrijavljeniKorisnikTableAnnotationComposer,
      $$PrijavljeniKorisnikTableCreateCompanionBuilder,
      $$PrijavljeniKorisnikTableUpdateCompanionBuilder,
      (
        PrijavljeniKorisnikData,
        BaseReferences<
          _$LokalnaBaza,
          $PrijavljeniKorisnikTable,
          PrijavljeniKorisnikData
        >,
      ),
      PrijavljeniKorisnikData,
      PrefetchHooks Function()
    >;
typedef $$RedOperacijaTableCreateCompanionBuilder =
    RedOperacijaCompanion Function({
      Value<int> id,
      required String kljuc,
      required String idKorisnika,
      required String idPrijave,
      required String operacija,
      Value<String?> problem,
      required DateTime napravljena,
    });
typedef $$RedOperacijaTableUpdateCompanionBuilder =
    RedOperacijaCompanion Function({
      Value<int> id,
      Value<String> kljuc,
      Value<String> idKorisnika,
      Value<String> idPrijave,
      Value<String> operacija,
      Value<String?> problem,
      Value<DateTime> napravljena,
    });

class $$RedOperacijaTableFilterComposer
    extends Composer<_$LokalnaBaza, $RedOperacijaTable> {
  $$RedOperacijaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kljuc => $composableBuilder(
    column: $table.kljuc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idKorisnika => $composableBuilder(
    column: $table.idKorisnika,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idPrijave => $composableBuilder(
    column: $table.idPrijave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operacija => $composableBuilder(
    column: $table.operacija,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get napravljena => $composableBuilder(
    column: $table.napravljena,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RedOperacijaTableOrderingComposer
    extends Composer<_$LokalnaBaza, $RedOperacijaTable> {
  $$RedOperacijaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kljuc => $composableBuilder(
    column: $table.kljuc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idKorisnika => $composableBuilder(
    column: $table.idKorisnika,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idPrijave => $composableBuilder(
    column: $table.idPrijave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operacija => $composableBuilder(
    column: $table.operacija,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get napravljena => $composableBuilder(
    column: $table.napravljena,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RedOperacijaTableAnnotationComposer
    extends Composer<_$LokalnaBaza, $RedOperacijaTable> {
  $$RedOperacijaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kljuc =>
      $composableBuilder(column: $table.kljuc, builder: (column) => column);

  GeneratedColumn<String> get idKorisnika => $composableBuilder(
    column: $table.idKorisnika,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idPrijave =>
      $composableBuilder(column: $table.idPrijave, builder: (column) => column);

  GeneratedColumn<String> get operacija =>
      $composableBuilder(column: $table.operacija, builder: (column) => column);

  GeneratedColumn<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => column);

  GeneratedColumn<DateTime> get napravljena => $composableBuilder(
    column: $table.napravljena,
    builder: (column) => column,
  );
}

class $$RedOperacijaTableTableManager
    extends
        RootTableManager<
          _$LokalnaBaza,
          $RedOperacijaTable,
          RedOperacijaData,
          $$RedOperacijaTableFilterComposer,
          $$RedOperacijaTableOrderingComposer,
          $$RedOperacijaTableAnnotationComposer,
          $$RedOperacijaTableCreateCompanionBuilder,
          $$RedOperacijaTableUpdateCompanionBuilder,
          (
            RedOperacijaData,
            BaseReferences<_$LokalnaBaza, $RedOperacijaTable, RedOperacijaData>,
          ),
          RedOperacijaData,
          PrefetchHooks Function()
        > {
  $$RedOperacijaTableTableManager(_$LokalnaBaza db, $RedOperacijaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RedOperacijaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RedOperacijaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RedOperacijaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kljuc = const Value.absent(),
                Value<String> idKorisnika = const Value.absent(),
                Value<String> idPrijave = const Value.absent(),
                Value<String> operacija = const Value.absent(),
                Value<String?> problem = const Value.absent(),
                Value<DateTime> napravljena = const Value.absent(),
              }) => RedOperacijaCompanion(
                id: id,
                kljuc: kljuc,
                idKorisnika: idKorisnika,
                idPrijave: idPrijave,
                operacija: operacija,
                problem: problem,
                napravljena: napravljena,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kljuc,
                required String idKorisnika,
                required String idPrijave,
                required String operacija,
                Value<String?> problem = const Value.absent(),
                required DateTime napravljena,
              }) => RedOperacijaCompanion.insert(
                id: id,
                kljuc: kljuc,
                idKorisnika: idKorisnika,
                idPrijave: idPrijave,
                operacija: operacija,
                problem: problem,
                napravljena: napravljena,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RedOperacijaTableProcessedTableManager =
    ProcessedTableManager<
      _$LokalnaBaza,
      $RedOperacijaTable,
      RedOperacijaData,
      $$RedOperacijaTableFilterComposer,
      $$RedOperacijaTableOrderingComposer,
      $$RedOperacijaTableAnnotationComposer,
      $$RedOperacijaTableCreateCompanionBuilder,
      $$RedOperacijaTableUpdateCompanionBuilder,
      (
        RedOperacijaData,
        BaseReferences<_$LokalnaBaza, $RedOperacijaTable, RedOperacijaData>,
      ),
      RedOperacijaData,
      PrefetchHooks Function()
    >;

class $LokalnaBazaManager {
  final _$LokalnaBaza _db;
  $LokalnaBazaManager(this._db);
  $$JavniPodaciTableTableManager get javniPodaci =>
      $$JavniPodaciTableTableManager(_db, _db.javniPodaci);
  $$PodaciStudentaTableTableManager get podaciStudenta =>
      $$PodaciStudentaTableTableManager(_db, _db.podaciStudenta);
  $$SacuvanePrijaveTableTableManager get sacuvanePrijave =>
      $$SacuvanePrijaveTableTableManager(_db, _db.sacuvanePrijave);
  $$PrijavljeniKorisnikTableTableManager get prijavljeniKorisnik =>
      $$PrijavljeniKorisnikTableTableManager(_db, _db.prijavljeniKorisnik);
  $$RedOperacijaTableTableManager get redOperacija =>
      $$RedOperacijaTableTableManager(_db, _db.redOperacija);
}
