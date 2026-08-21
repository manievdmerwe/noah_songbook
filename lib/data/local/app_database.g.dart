// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LanguagesTable extends Languages
    with TableInfo<$LanguagesTable, Language> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LanguagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nativeNameMeta = const VerificationMeta(
    'nativeName',
  );
  @override
  late final GeneratedColumn<String> nativeName = GeneratedColumn<String>(
    'native_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, name, nativeName, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'languages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Language> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('native_name')) {
      context.handle(
        _nativeNameMeta,
        nativeName.isAcceptableOrUnknown(data['native_name']!, _nativeNameMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Language map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Language(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nativeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_name'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $LanguagesTable createAlias(String alias) {
    return $LanguagesTable(attachedDatabase, alias);
  }
}

class Language extends DataClass implements Insertable<Language> {
  final String id;
  final String code;
  final String name;
  final String? nativeName;
  final int sortOrder;
  const Language({
    required this.id,
    required this.code,
    required this.name,
    this.nativeName,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nativeName != null) {
      map['native_name'] = Variable<String>(nativeName);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  LanguagesCompanion toCompanion(bool nullToAbsent) {
    return LanguagesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      nativeName: nativeName == null && nullToAbsent
          ? const Value.absent()
          : Value(nativeName),
      sortOrder: Value(sortOrder),
    );
  }

  factory Language.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Language(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      nativeName: serializer.fromJson<String?>(json['nativeName']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'nativeName': serializer.toJson<String?>(nativeName),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Language copyWith({
    String? id,
    String? code,
    String? name,
    Value<String?> nativeName = const Value.absent(),
    int? sortOrder,
  }) => Language(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    nativeName: nativeName.present ? nativeName.value : this.nativeName,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Language copyWithCompanion(LanguagesCompanion data) {
    return Language(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      nativeName: data.nativeName.present
          ? data.nativeName.value
          : this.nativeName,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Language(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('nativeName: $nativeName, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name, nativeName, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Language &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.nativeName == this.nativeName &&
          other.sortOrder == this.sortOrder);
}

class LanguagesCompanion extends UpdateCompanion<Language> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String?> nativeName;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const LanguagesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.nativeName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LanguagesCompanion.insert({
    required String id,
    required String code,
    required String name,
    this.nativeName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name);
  static Insertable<Language> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? nativeName,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (nativeName != null) 'native_name': nativeName,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LanguagesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String?>? nativeName,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return LanguagesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nativeName.present) {
      map['native_name'] = Variable<String>(nativeName.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LanguagesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('nativeName: $nativeName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VoicePartsTable extends VoiceParts
    with TableInfo<$VoicePartsTable, VoicePart> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoicePartsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voice_parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoicePart> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoicePart map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoicePart(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $VoicePartsTable createAlias(String alias) {
    return $VoicePartsTable(attachedDatabase, alias);
  }
}

class VoicePart extends DataClass implements Insertable<VoicePart> {
  final String id;
  final String code;
  final String name;
  final int sortOrder;
  const VoicePart({
    required this.id,
    required this.code,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  VoicePartsCompanion toCompanion(bool nullToAbsent) {
    return VoicePartsCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory VoicePart.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoicePart(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  VoicePart copyWith({
    String? id,
    String? code,
    String? name,
    int? sortOrder,
  }) => VoicePart(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  VoicePart copyWithCompanion(VoicePartsCompanion data) {
    return VoicePart(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoicePart(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoicePart &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class VoicePartsCompanion extends UpdateCompanion<VoicePart> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const VoicePartsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VoicePartsCompanion.insert({
    required String id,
    required String code,
    required String name,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name);
  static Insertable<VoicePart> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VoicePartsCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return VoicePartsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoicePartsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongbookTypesTable extends SongbookTypes
    with TableInfo<$SongbookTypesTable, SongbookType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongbookTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songbook_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongbookType> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SongbookType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongbookType(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SongbookTypesTable createAlias(String alias) {
    return $SongbookTypesTable(attachedDatabase, alias);
  }
}

class SongbookType extends DataClass implements Insertable<SongbookType> {
  final String id;
  final String code;
  final String name;
  const SongbookType({
    required this.id,
    required this.code,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    return map;
  }

  SongbookTypesCompanion toCompanion(bool nullToAbsent) {
    return SongbookTypesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
    );
  }

  factory SongbookType.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongbookType(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
    };
  }

  SongbookType copyWith({String? id, String? code, String? name}) =>
      SongbookType(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
      );
  SongbookType copyWithCompanion(SongbookTypesCompanion data) {
    return SongbookType(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongbookType(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongbookType &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name);
}

class SongbookTypesCompanion extends UpdateCompanion<SongbookType> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<int> rowid;
  const SongbookTypesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongbookTypesCompanion.insert({
    required String id,
    required String code,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name);
  static Insertable<SongbookType> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongbookTypesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return SongbookTypesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongbookTypesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongbooksTable extends Songbooks
    with TableInfo<$SongbooksTable, Songbook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongbooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _songbookTypeIdMeta = const VerificationMeta(
    'songbookTypeId',
  );
  @override
  late final GeneratedColumn<String> songbookTypeId = GeneratedColumn<String>(
    'songbook_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerCommunityIdMeta = const VerificationMeta(
    'ownerCommunityId',
  );
  @override
  late final GeneratedColumn<String> ownerCommunityId = GeneratedColumn<String>(
    'owner_community_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _friendlyNameMeta = const VerificationMeta(
    'friendlyName',
  );
  @override
  late final GeneratedColumn<String> friendlyName = GeneratedColumn<String>(
    'friendly_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPublicMeta = const VerificationMeta(
    'isPublic',
  );
  @override
  late final GeneratedColumn<bool> isPublic = GeneratedColumn<bool>(
    'is_public',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_public" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDefaultHymnalMeta = const VerificationMeta(
    'isDefaultHymnal',
  );
  @override
  late final GeneratedColumn<bool> isDefaultHymnal = GeneratedColumn<bool>(
    'is_default_hymnal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default_hymnal" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deletedAt,
    id,
    churchId,
    songbookTypeId,
    ownerCommunityId,
    friendlyName,
    description,
    coverUrl,
    isPublic,
    isDefaultHymnal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songbooks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Songbook> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    }
    if (data.containsKey('songbook_type_id')) {
      context.handle(
        _songbookTypeIdMeta,
        songbookTypeId.isAcceptableOrUnknown(
          data['songbook_type_id']!,
          _songbookTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_songbookTypeIdMeta);
    }
    if (data.containsKey('owner_community_id')) {
      context.handle(
        _ownerCommunityIdMeta,
        ownerCommunityId.isAcceptableOrUnknown(
          data['owner_community_id']!,
          _ownerCommunityIdMeta,
        ),
      );
    }
    if (data.containsKey('friendly_name')) {
      context.handle(
        _friendlyNameMeta,
        friendlyName.isAcceptableOrUnknown(
          data['friendly_name']!,
          _friendlyNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_friendlyNameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('is_public')) {
      context.handle(
        _isPublicMeta,
        isPublic.isAcceptableOrUnknown(data['is_public']!, _isPublicMeta),
      );
    }
    if (data.containsKey('is_default_hymnal')) {
      context.handle(
        _isDefaultHymnalMeta,
        isDefaultHymnal.isAcceptableOrUnknown(
          data['is_default_hymnal']!,
          _isDefaultHymnalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Songbook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Songbook(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      ),
      songbookTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}songbook_type_id'],
      )!,
      ownerCommunityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_community_id'],
      ),
      friendlyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}friendly_name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      ),
      isPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_public'],
      )!,
      isDefaultHymnal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default_hymnal'],
      )!,
    );
  }

  @override
  $SongbooksTable createAlias(String alias) {
    return $SongbooksTable(attachedDatabase, alias);
  }
}

class Songbook extends DataClass implements Insertable<Songbook> {
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String id;
  final String? churchId;
  final String songbookTypeId;
  final String? ownerCommunityId;
  final String friendlyName;
  final String? description;
  final String? coverUrl;
  final bool isPublic;
  final bool isDefaultHymnal;
  const Songbook({
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    this.churchId,
    required this.songbookTypeId,
    this.ownerCommunityId,
    required this.friendlyName,
    this.description,
    this.coverUrl,
    required this.isPublic,
    required this.isDefaultHymnal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || churchId != null) {
      map['church_id'] = Variable<String>(churchId);
    }
    map['songbook_type_id'] = Variable<String>(songbookTypeId);
    if (!nullToAbsent || ownerCommunityId != null) {
      map['owner_community_id'] = Variable<String>(ownerCommunityId);
    }
    map['friendly_name'] = Variable<String>(friendlyName);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    map['is_public'] = Variable<bool>(isPublic);
    map['is_default_hymnal'] = Variable<bool>(isDefaultHymnal);
    return map;
  }

  SongbooksCompanion toCompanion(bool nullToAbsent) {
    return SongbooksCompanion(
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      churchId: churchId == null && nullToAbsent
          ? const Value.absent()
          : Value(churchId),
      songbookTypeId: Value(songbookTypeId),
      ownerCommunityId: ownerCommunityId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerCommunityId),
      friendlyName: Value(friendlyName),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      isPublic: Value(isPublic),
      isDefaultHymnal: Value(isDefaultHymnal),
    );
  }

  factory Songbook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Songbook(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      churchId: serializer.fromJson<String?>(json['churchId']),
      songbookTypeId: serializer.fromJson<String>(json['songbookTypeId']),
      ownerCommunityId: serializer.fromJson<String?>(json['ownerCommunityId']),
      friendlyName: serializer.fromJson<String>(json['friendlyName']),
      description: serializer.fromJson<String?>(json['description']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      isPublic: serializer.fromJson<bool>(json['isPublic']),
      isDefaultHymnal: serializer.fromJson<bool>(json['isDefaultHymnal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'churchId': serializer.toJson<String?>(churchId),
      'songbookTypeId': serializer.toJson<String>(songbookTypeId),
      'ownerCommunityId': serializer.toJson<String?>(ownerCommunityId),
      'friendlyName': serializer.toJson<String>(friendlyName),
      'description': serializer.toJson<String?>(description),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'isPublic': serializer.toJson<bool>(isPublic),
      'isDefaultHymnal': serializer.toJson<bool>(isDefaultHymnal),
    };
  }

  Songbook copyWith({
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? id,
    Value<String?> churchId = const Value.absent(),
    String? songbookTypeId,
    Value<String?> ownerCommunityId = const Value.absent(),
    String? friendlyName,
    Value<String?> description = const Value.absent(),
    Value<String?> coverUrl = const Value.absent(),
    bool? isPublic,
    bool? isDefaultHymnal,
  }) => Songbook(
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    churchId: churchId.present ? churchId.value : this.churchId,
    songbookTypeId: songbookTypeId ?? this.songbookTypeId,
    ownerCommunityId: ownerCommunityId.present
        ? ownerCommunityId.value
        : this.ownerCommunityId,
    friendlyName: friendlyName ?? this.friendlyName,
    description: description.present ? description.value : this.description,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    isPublic: isPublic ?? this.isPublic,
    isDefaultHymnal: isDefaultHymnal ?? this.isDefaultHymnal,
  );
  Songbook copyWithCompanion(SongbooksCompanion data) {
    return Songbook(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      songbookTypeId: data.songbookTypeId.present
          ? data.songbookTypeId.value
          : this.songbookTypeId,
      ownerCommunityId: data.ownerCommunityId.present
          ? data.ownerCommunityId.value
          : this.ownerCommunityId,
      friendlyName: data.friendlyName.present
          ? data.friendlyName.value
          : this.friendlyName,
      description: data.description.present
          ? data.description.value
          : this.description,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      isPublic: data.isPublic.present ? data.isPublic.value : this.isPublic,
      isDefaultHymnal: data.isDefaultHymnal.present
          ? data.isDefaultHymnal.value
          : this.isDefaultHymnal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Songbook(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('songbookTypeId: $songbookTypeId, ')
          ..write('ownerCommunityId: $ownerCommunityId, ')
          ..write('friendlyName: $friendlyName, ')
          ..write('description: $description, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('isPublic: $isPublic, ')
          ..write('isDefaultHymnal: $isDefaultHymnal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deletedAt,
    id,
    churchId,
    songbookTypeId,
    ownerCommunityId,
    friendlyName,
    description,
    coverUrl,
    isPublic,
    isDefaultHymnal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Songbook &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.churchId == this.churchId &&
          other.songbookTypeId == this.songbookTypeId &&
          other.ownerCommunityId == this.ownerCommunityId &&
          other.friendlyName == this.friendlyName &&
          other.description == this.description &&
          other.coverUrl == this.coverUrl &&
          other.isPublic == this.isPublic &&
          other.isDefaultHymnal == this.isDefaultHymnal);
}

class SongbooksCompanion extends UpdateCompanion<Songbook> {
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> id;
  final Value<String?> churchId;
  final Value<String> songbookTypeId;
  final Value<String?> ownerCommunityId;
  final Value<String> friendlyName;
  final Value<String?> description;
  final Value<String?> coverUrl;
  final Value<bool> isPublic;
  final Value<bool> isDefaultHymnal;
  final Value<int> rowid;
  const SongbooksCompanion({
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.churchId = const Value.absent(),
    this.songbookTypeId = const Value.absent(),
    this.ownerCommunityId = const Value.absent(),
    this.friendlyName = const Value.absent(),
    this.description = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.isDefaultHymnal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongbooksCompanion.insert({
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String id,
    this.churchId = const Value.absent(),
    required String songbookTypeId,
    this.ownerCommunityId = const Value.absent(),
    required String friendlyName,
    this.description = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.isDefaultHymnal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       songbookTypeId = Value(songbookTypeId),
       friendlyName = Value(friendlyName);
  static Insertable<Songbook> custom({
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? id,
    Expression<String>? churchId,
    Expression<String>? songbookTypeId,
    Expression<String>? ownerCommunityId,
    Expression<String>? friendlyName,
    Expression<String>? description,
    Expression<String>? coverUrl,
    Expression<bool>? isPublic,
    Expression<bool>? isDefaultHymnal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (churchId != null) 'church_id': churchId,
      if (songbookTypeId != null) 'songbook_type_id': songbookTypeId,
      if (ownerCommunityId != null) 'owner_community_id': ownerCommunityId,
      if (friendlyName != null) 'friendly_name': friendlyName,
      if (description != null) 'description': description,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (isPublic != null) 'is_public': isPublic,
      if (isDefaultHymnal != null) 'is_default_hymnal': isDefaultHymnal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongbooksCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? id,
    Value<String?>? churchId,
    Value<String>? songbookTypeId,
    Value<String?>? ownerCommunityId,
    Value<String>? friendlyName,
    Value<String?>? description,
    Value<String?>? coverUrl,
    Value<bool>? isPublic,
    Value<bool>? isDefaultHymnal,
    Value<int>? rowid,
  }) {
    return SongbooksCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      churchId: churchId ?? this.churchId,
      songbookTypeId: songbookTypeId ?? this.songbookTypeId,
      ownerCommunityId: ownerCommunityId ?? this.ownerCommunityId,
      friendlyName: friendlyName ?? this.friendlyName,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      isPublic: isPublic ?? this.isPublic,
      isDefaultHymnal: isDefaultHymnal ?? this.isDefaultHymnal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (songbookTypeId.present) {
      map['songbook_type_id'] = Variable<String>(songbookTypeId.value);
    }
    if (ownerCommunityId.present) {
      map['owner_community_id'] = Variable<String>(ownerCommunityId.value);
    }
    if (friendlyName.present) {
      map['friendly_name'] = Variable<String>(friendlyName.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (isPublic.present) {
      map['is_public'] = Variable<bool>(isPublic.value);
    }
    if (isDefaultHymnal.present) {
      map['is_default_hymnal'] = Variable<bool>(isDefaultHymnal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongbooksCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('songbookTypeId: $songbookTypeId, ')
          ..write('ownerCommunityId: $ownerCommunityId, ')
          ..write('friendlyName: $friendlyName, ')
          ..write('description: $description, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('isPublic: $isPublic, ')
          ..write('isDefaultHymnal: $isDefaultHymnal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongsTable extends Songs with TableInfo<$SongsTable, Song> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canonicalNumberMeta = const VerificationMeta(
    'canonicalNumber',
  );
  @override
  late final GeneratedColumn<int> canonicalNumber = GeneratedColumn<int>(
    'canonical_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAssignedNumberMeta =
      const VerificationMeta('userAssignedNumber');
  @override
  late final GeneratedColumn<String> userAssignedNumber =
      GeneratedColumn<String>(
        'user_assigned_number',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleNormalizedMeta = const VerificationMeta(
    'titleNormalized',
  );
  @override
  late final GeneratedColumn<String> titleNormalized = GeneratedColumn<String>(
    'title_normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keySignatureMeta = const VerificationMeta(
    'keySignature',
  );
  @override
  late final GeneratedColumn<String> keySignature = GeneratedColumn<String>(
    'key_signature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tempoBpmMeta = const VerificationMeta(
    'tempoBpm',
  );
  @override
  late final GeneratedColumn<int> tempoBpm = GeneratedColumn<int>(
    'tempo_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeSignatureMeta = const VerificationMeta(
    'timeSignature',
  );
  @override
  late final GeneratedColumn<String> timeSignature = GeneratedColumn<String>(
    'time_signature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scorePdfUrlMeta = const VerificationMeta(
    'scorePdfUrl',
  );
  @override
  late final GeneratedColumn<String> scorePdfUrl = GeneratedColumn<String>(
    'score_pdf_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deletedAt,
    id,
    churchId,
    canonicalNumber,
    userAssignedNumber,
    title,
    titleNormalized,
    genre,
    category,
    keySignature,
    tempoBpm,
    timeSignature,
    scorePdfUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Song> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    }
    if (data.containsKey('canonical_number')) {
      context.handle(
        _canonicalNumberMeta,
        canonicalNumber.isAcceptableOrUnknown(
          data['canonical_number']!,
          _canonicalNumberMeta,
        ),
      );
    }
    if (data.containsKey('user_assigned_number')) {
      context.handle(
        _userAssignedNumberMeta,
        userAssignedNumber.isAcceptableOrUnknown(
          data['user_assigned_number']!,
          _userAssignedNumberMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('title_normalized')) {
      context.handle(
        _titleNormalizedMeta,
        titleNormalized.isAcceptableOrUnknown(
          data['title_normalized']!,
          _titleNormalizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titleNormalizedMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('key_signature')) {
      context.handle(
        _keySignatureMeta,
        keySignature.isAcceptableOrUnknown(
          data['key_signature']!,
          _keySignatureMeta,
        ),
      );
    }
    if (data.containsKey('tempo_bpm')) {
      context.handle(
        _tempoBpmMeta,
        tempoBpm.isAcceptableOrUnknown(data['tempo_bpm']!, _tempoBpmMeta),
      );
    }
    if (data.containsKey('time_signature')) {
      context.handle(
        _timeSignatureMeta,
        timeSignature.isAcceptableOrUnknown(
          data['time_signature']!,
          _timeSignatureMeta,
        ),
      );
    }
    if (data.containsKey('score_pdf_url')) {
      context.handle(
        _scorePdfUrlMeta,
        scorePdfUrl.isAcceptableOrUnknown(
          data['score_pdf_url']!,
          _scorePdfUrlMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Song map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Song(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      ),
      canonicalNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}canonical_number'],
      ),
      userAssignedNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_assigned_number'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      titleNormalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_normalized'],
      )!,
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      keySignature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_signature'],
      ),
      tempoBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tempo_bpm'],
      ),
      timeSignature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_signature'],
      ),
      scorePdfUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}score_pdf_url'],
      ),
    );
  }

  @override
  $SongsTable createAlias(String alias) {
    return $SongsTable(attachedDatabase, alias);
  }
}

class Song extends DataClass implements Insertable<Song> {
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String id;
  final String? churchId;
  final int? canonicalNumber;
  final String? userAssignedNumber;
  final String title;

  /// Lower-cased [title], written on upsert. Search does `LIKE '%q%'` against
  /// this so it never has to lower-case a column at query time.
  ///
  /// Deliberately NOT SQLite FTS5: FTS is unavailable in some WASM builds, and
  /// a hymnal is a few thousand rows, where a scan over an indexed TEXT column
  /// is already instant. Revisit only if the corpus grows by orders of
  /// magnitude.
  final String titleNormalized;
  final String? genre;
  final String? category;
  final String? keySignature;
  final int? tempoBpm;
  final String? timeSignature;
  final String? scorePdfUrl;
  const Song({
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    this.churchId,
    this.canonicalNumber,
    this.userAssignedNumber,
    required this.title,
    required this.titleNormalized,
    this.genre,
    this.category,
    this.keySignature,
    this.tempoBpm,
    this.timeSignature,
    this.scorePdfUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || churchId != null) {
      map['church_id'] = Variable<String>(churchId);
    }
    if (!nullToAbsent || canonicalNumber != null) {
      map['canonical_number'] = Variable<int>(canonicalNumber);
    }
    if (!nullToAbsent || userAssignedNumber != null) {
      map['user_assigned_number'] = Variable<String>(userAssignedNumber);
    }
    map['title'] = Variable<String>(title);
    map['title_normalized'] = Variable<String>(titleNormalized);
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || keySignature != null) {
      map['key_signature'] = Variable<String>(keySignature);
    }
    if (!nullToAbsent || tempoBpm != null) {
      map['tempo_bpm'] = Variable<int>(tempoBpm);
    }
    if (!nullToAbsent || timeSignature != null) {
      map['time_signature'] = Variable<String>(timeSignature);
    }
    if (!nullToAbsent || scorePdfUrl != null) {
      map['score_pdf_url'] = Variable<String>(scorePdfUrl);
    }
    return map;
  }

  SongsCompanion toCompanion(bool nullToAbsent) {
    return SongsCompanion(
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      churchId: churchId == null && nullToAbsent
          ? const Value.absent()
          : Value(churchId),
      canonicalNumber: canonicalNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(canonicalNumber),
      userAssignedNumber: userAssignedNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(userAssignedNumber),
      title: Value(title),
      titleNormalized: Value(titleNormalized),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      keySignature: keySignature == null && nullToAbsent
          ? const Value.absent()
          : Value(keySignature),
      tempoBpm: tempoBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(tempoBpm),
      timeSignature: timeSignature == null && nullToAbsent
          ? const Value.absent()
          : Value(timeSignature),
      scorePdfUrl: scorePdfUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(scorePdfUrl),
    );
  }

  factory Song.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Song(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      churchId: serializer.fromJson<String?>(json['churchId']),
      canonicalNumber: serializer.fromJson<int?>(json['canonicalNumber']),
      userAssignedNumber: serializer.fromJson<String?>(
        json['userAssignedNumber'],
      ),
      title: serializer.fromJson<String>(json['title']),
      titleNormalized: serializer.fromJson<String>(json['titleNormalized']),
      genre: serializer.fromJson<String?>(json['genre']),
      category: serializer.fromJson<String?>(json['category']),
      keySignature: serializer.fromJson<String?>(json['keySignature']),
      tempoBpm: serializer.fromJson<int?>(json['tempoBpm']),
      timeSignature: serializer.fromJson<String?>(json['timeSignature']),
      scorePdfUrl: serializer.fromJson<String?>(json['scorePdfUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'churchId': serializer.toJson<String?>(churchId),
      'canonicalNumber': serializer.toJson<int?>(canonicalNumber),
      'userAssignedNumber': serializer.toJson<String?>(userAssignedNumber),
      'title': serializer.toJson<String>(title),
      'titleNormalized': serializer.toJson<String>(titleNormalized),
      'genre': serializer.toJson<String?>(genre),
      'category': serializer.toJson<String?>(category),
      'keySignature': serializer.toJson<String?>(keySignature),
      'tempoBpm': serializer.toJson<int?>(tempoBpm),
      'timeSignature': serializer.toJson<String?>(timeSignature),
      'scorePdfUrl': serializer.toJson<String?>(scorePdfUrl),
    };
  }

  Song copyWith({
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? id,
    Value<String?> churchId = const Value.absent(),
    Value<int?> canonicalNumber = const Value.absent(),
    Value<String?> userAssignedNumber = const Value.absent(),
    String? title,
    String? titleNormalized,
    Value<String?> genre = const Value.absent(),
    Value<String?> category = const Value.absent(),
    Value<String?> keySignature = const Value.absent(),
    Value<int?> tempoBpm = const Value.absent(),
    Value<String?> timeSignature = const Value.absent(),
    Value<String?> scorePdfUrl = const Value.absent(),
  }) => Song(
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    churchId: churchId.present ? churchId.value : this.churchId,
    canonicalNumber: canonicalNumber.present
        ? canonicalNumber.value
        : this.canonicalNumber,
    userAssignedNumber: userAssignedNumber.present
        ? userAssignedNumber.value
        : this.userAssignedNumber,
    title: title ?? this.title,
    titleNormalized: titleNormalized ?? this.titleNormalized,
    genre: genre.present ? genre.value : this.genre,
    category: category.present ? category.value : this.category,
    keySignature: keySignature.present ? keySignature.value : this.keySignature,
    tempoBpm: tempoBpm.present ? tempoBpm.value : this.tempoBpm,
    timeSignature: timeSignature.present
        ? timeSignature.value
        : this.timeSignature,
    scorePdfUrl: scorePdfUrl.present ? scorePdfUrl.value : this.scorePdfUrl,
  );
  Song copyWithCompanion(SongsCompanion data) {
    return Song(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      canonicalNumber: data.canonicalNumber.present
          ? data.canonicalNumber.value
          : this.canonicalNumber,
      userAssignedNumber: data.userAssignedNumber.present
          ? data.userAssignedNumber.value
          : this.userAssignedNumber,
      title: data.title.present ? data.title.value : this.title,
      titleNormalized: data.titleNormalized.present
          ? data.titleNormalized.value
          : this.titleNormalized,
      genre: data.genre.present ? data.genre.value : this.genre,
      category: data.category.present ? data.category.value : this.category,
      keySignature: data.keySignature.present
          ? data.keySignature.value
          : this.keySignature,
      tempoBpm: data.tempoBpm.present ? data.tempoBpm.value : this.tempoBpm,
      timeSignature: data.timeSignature.present
          ? data.timeSignature.value
          : this.timeSignature,
      scorePdfUrl: data.scorePdfUrl.present
          ? data.scorePdfUrl.value
          : this.scorePdfUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Song(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('canonicalNumber: $canonicalNumber, ')
          ..write('userAssignedNumber: $userAssignedNumber, ')
          ..write('title: $title, ')
          ..write('titleNormalized: $titleNormalized, ')
          ..write('genre: $genre, ')
          ..write('category: $category, ')
          ..write('keySignature: $keySignature, ')
          ..write('tempoBpm: $tempoBpm, ')
          ..write('timeSignature: $timeSignature, ')
          ..write('scorePdfUrl: $scorePdfUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deletedAt,
    id,
    churchId,
    canonicalNumber,
    userAssignedNumber,
    title,
    titleNormalized,
    genre,
    category,
    keySignature,
    tempoBpm,
    timeSignature,
    scorePdfUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Song &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.churchId == this.churchId &&
          other.canonicalNumber == this.canonicalNumber &&
          other.userAssignedNumber == this.userAssignedNumber &&
          other.title == this.title &&
          other.titleNormalized == this.titleNormalized &&
          other.genre == this.genre &&
          other.category == this.category &&
          other.keySignature == this.keySignature &&
          other.tempoBpm == this.tempoBpm &&
          other.timeSignature == this.timeSignature &&
          other.scorePdfUrl == this.scorePdfUrl);
}

class SongsCompanion extends UpdateCompanion<Song> {
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> id;
  final Value<String?> churchId;
  final Value<int?> canonicalNumber;
  final Value<String?> userAssignedNumber;
  final Value<String> title;
  final Value<String> titleNormalized;
  final Value<String?> genre;
  final Value<String?> category;
  final Value<String?> keySignature;
  final Value<int?> tempoBpm;
  final Value<String?> timeSignature;
  final Value<String?> scorePdfUrl;
  final Value<int> rowid;
  const SongsCompanion({
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.churchId = const Value.absent(),
    this.canonicalNumber = const Value.absent(),
    this.userAssignedNumber = const Value.absent(),
    this.title = const Value.absent(),
    this.titleNormalized = const Value.absent(),
    this.genre = const Value.absent(),
    this.category = const Value.absent(),
    this.keySignature = const Value.absent(),
    this.tempoBpm = const Value.absent(),
    this.timeSignature = const Value.absent(),
    this.scorePdfUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongsCompanion.insert({
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String id,
    this.churchId = const Value.absent(),
    this.canonicalNumber = const Value.absent(),
    this.userAssignedNumber = const Value.absent(),
    required String title,
    required String titleNormalized,
    this.genre = const Value.absent(),
    this.category = const Value.absent(),
    this.keySignature = const Value.absent(),
    this.tempoBpm = const Value.absent(),
    this.timeSignature = const Value.absent(),
    this.scorePdfUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       title = Value(title),
       titleNormalized = Value(titleNormalized);
  static Insertable<Song> custom({
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? id,
    Expression<String>? churchId,
    Expression<int>? canonicalNumber,
    Expression<String>? userAssignedNumber,
    Expression<String>? title,
    Expression<String>? titleNormalized,
    Expression<String>? genre,
    Expression<String>? category,
    Expression<String>? keySignature,
    Expression<int>? tempoBpm,
    Expression<String>? timeSignature,
    Expression<String>? scorePdfUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (churchId != null) 'church_id': churchId,
      if (canonicalNumber != null) 'canonical_number': canonicalNumber,
      if (userAssignedNumber != null)
        'user_assigned_number': userAssignedNumber,
      if (title != null) 'title': title,
      if (titleNormalized != null) 'title_normalized': titleNormalized,
      if (genre != null) 'genre': genre,
      if (category != null) 'category': category,
      if (keySignature != null) 'key_signature': keySignature,
      if (tempoBpm != null) 'tempo_bpm': tempoBpm,
      if (timeSignature != null) 'time_signature': timeSignature,
      if (scorePdfUrl != null) 'score_pdf_url': scorePdfUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? id,
    Value<String?>? churchId,
    Value<int?>? canonicalNumber,
    Value<String?>? userAssignedNumber,
    Value<String>? title,
    Value<String>? titleNormalized,
    Value<String?>? genre,
    Value<String?>? category,
    Value<String?>? keySignature,
    Value<int?>? tempoBpm,
    Value<String?>? timeSignature,
    Value<String?>? scorePdfUrl,
    Value<int>? rowid,
  }) {
    return SongsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      churchId: churchId ?? this.churchId,
      canonicalNumber: canonicalNumber ?? this.canonicalNumber,
      userAssignedNumber: userAssignedNumber ?? this.userAssignedNumber,
      title: title ?? this.title,
      titleNormalized: titleNormalized ?? this.titleNormalized,
      genre: genre ?? this.genre,
      category: category ?? this.category,
      keySignature: keySignature ?? this.keySignature,
      tempoBpm: tempoBpm ?? this.tempoBpm,
      timeSignature: timeSignature ?? this.timeSignature,
      scorePdfUrl: scorePdfUrl ?? this.scorePdfUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (canonicalNumber.present) {
      map['canonical_number'] = Variable<int>(canonicalNumber.value);
    }
    if (userAssignedNumber.present) {
      map['user_assigned_number'] = Variable<String>(userAssignedNumber.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (titleNormalized.present) {
      map['title_normalized'] = Variable<String>(titleNormalized.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (keySignature.present) {
      map['key_signature'] = Variable<String>(keySignature.value);
    }
    if (tempoBpm.present) {
      map['tempo_bpm'] = Variable<int>(tempoBpm.value);
    }
    if (timeSignature.present) {
      map['time_signature'] = Variable<String>(timeSignature.value);
    }
    if (scorePdfUrl.present) {
      map['score_pdf_url'] = Variable<String>(scorePdfUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('canonicalNumber: $canonicalNumber, ')
          ..write('userAssignedNumber: $userAssignedNumber, ')
          ..write('title: $title, ')
          ..write('titleNormalized: $titleNormalized, ')
          ..write('genre: $genre, ')
          ..write('category: $category, ')
          ..write('keySignature: $keySignature, ')
          ..write('tempoBpm: $tempoBpm, ')
          ..write('timeSignature: $timeSignature, ')
          ..write('scorePdfUrl: $scorePdfUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongbookSongsTable extends SongbookSongs
    with TableInfo<$SongbookSongsTable, SongbookSong> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongbookSongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _songbookIdMeta = const VerificationMeta(
    'songbookId',
  );
  @override
  late final GeneratedColumn<String> songbookId = GeneratedColumn<String>(
    'songbook_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberInBookMeta = const VerificationMeta(
    'numberInBook',
  );
  @override
  late final GeneratedColumn<int> numberInBook = GeneratedColumn<int>(
    'number_in_book',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numberInBookTextMeta = const VerificationMeta(
    'numberInBookText',
  );
  @override
  late final GeneratedColumn<String> numberInBookText = GeneratedColumn<String>(
    'number_in_book_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deletedAt,
    songbookId,
    songId,
    numberInBook,
    numberInBookText,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songbook_songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongbookSong> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('songbook_id')) {
      context.handle(
        _songbookIdMeta,
        songbookId.isAcceptableOrUnknown(data['songbook_id']!, _songbookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songbookIdMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('number_in_book')) {
      context.handle(
        _numberInBookMeta,
        numberInBook.isAcceptableOrUnknown(
          data['number_in_book']!,
          _numberInBookMeta,
        ),
      );
    }
    if (data.containsKey('number_in_book_text')) {
      context.handle(
        _numberInBookTextMeta,
        numberInBookText.isAcceptableOrUnknown(
          data['number_in_book_text']!,
          _numberInBookTextMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {songbookId, songId};
  @override
  SongbookSong map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongbookSong(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      songbookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}songbook_id'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      numberInBook: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number_in_book'],
      ),
      numberInBookText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number_in_book_text'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      ),
    );
  }

  @override
  $SongbookSongsTable createAlias(String alias) {
    return $SongbookSongsTable(attachedDatabase, alias);
  }
}

class SongbookSong extends DataClass implements Insertable<SongbookSong> {
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String songbookId;
  final String songId;
  final int? numberInBook;

  /// [numberInBook] as text, written on upsert. Lets the search box do prefix
  /// matching — typing "1" offers 1, 10, 12, 100 — which integer comparison
  /// cannot express without awkward range arithmetic.
  final String? numberInBookText;
  final int? position;
  const SongbookSong({
    required this.updatedAt,
    this.deletedAt,
    required this.songbookId,
    required this.songId,
    this.numberInBook,
    this.numberInBookText,
    this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['songbook_id'] = Variable<String>(songbookId);
    map['song_id'] = Variable<String>(songId);
    if (!nullToAbsent || numberInBook != null) {
      map['number_in_book'] = Variable<int>(numberInBook);
    }
    if (!nullToAbsent || numberInBookText != null) {
      map['number_in_book_text'] = Variable<String>(numberInBookText);
    }
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<int>(position);
    }
    return map;
  }

  SongbookSongsCompanion toCompanion(bool nullToAbsent) {
    return SongbookSongsCompanion(
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      songbookId: Value(songbookId),
      songId: Value(songId),
      numberInBook: numberInBook == null && nullToAbsent
          ? const Value.absent()
          : Value(numberInBook),
      numberInBookText: numberInBookText == null && nullToAbsent
          ? const Value.absent()
          : Value(numberInBookText),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
    );
  }

  factory SongbookSong.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongbookSong(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      songbookId: serializer.fromJson<String>(json['songbookId']),
      songId: serializer.fromJson<String>(json['songId']),
      numberInBook: serializer.fromJson<int?>(json['numberInBook']),
      numberInBookText: serializer.fromJson<String?>(json['numberInBookText']),
      position: serializer.fromJson<int?>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'songbookId': serializer.toJson<String>(songbookId),
      'songId': serializer.toJson<String>(songId),
      'numberInBook': serializer.toJson<int?>(numberInBook),
      'numberInBookText': serializer.toJson<String?>(numberInBookText),
      'position': serializer.toJson<int?>(position),
    };
  }

  SongbookSong copyWith({
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? songbookId,
    String? songId,
    Value<int?> numberInBook = const Value.absent(),
    Value<String?> numberInBookText = const Value.absent(),
    Value<int?> position = const Value.absent(),
  }) => SongbookSong(
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    songbookId: songbookId ?? this.songbookId,
    songId: songId ?? this.songId,
    numberInBook: numberInBook.present ? numberInBook.value : this.numberInBook,
    numberInBookText: numberInBookText.present
        ? numberInBookText.value
        : this.numberInBookText,
    position: position.present ? position.value : this.position,
  );
  SongbookSong copyWithCompanion(SongbookSongsCompanion data) {
    return SongbookSong(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      songbookId: data.songbookId.present
          ? data.songbookId.value
          : this.songbookId,
      songId: data.songId.present ? data.songId.value : this.songId,
      numberInBook: data.numberInBook.present
          ? data.numberInBook.value
          : this.numberInBook,
      numberInBookText: data.numberInBookText.present
          ? data.numberInBookText.value
          : this.numberInBookText,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongbookSong(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('songbookId: $songbookId, ')
          ..write('songId: $songId, ')
          ..write('numberInBook: $numberInBook, ')
          ..write('numberInBookText: $numberInBookText, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deletedAt,
    songbookId,
    songId,
    numberInBook,
    numberInBookText,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongbookSong &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.songbookId == this.songbookId &&
          other.songId == this.songId &&
          other.numberInBook == this.numberInBook &&
          other.numberInBookText == this.numberInBookText &&
          other.position == this.position);
}

class SongbookSongsCompanion extends UpdateCompanion<SongbookSong> {
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> songbookId;
  final Value<String> songId;
  final Value<int?> numberInBook;
  final Value<String?> numberInBookText;
  final Value<int?> position;
  final Value<int> rowid;
  const SongbookSongsCompanion({
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.songbookId = const Value.absent(),
    this.songId = const Value.absent(),
    this.numberInBook = const Value.absent(),
    this.numberInBookText = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongbookSongsCompanion.insert({
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String songbookId,
    required String songId,
    this.numberInBook = const Value.absent(),
    this.numberInBookText = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       songbookId = Value(songbookId),
       songId = Value(songId);
  static Insertable<SongbookSong> custom({
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? songbookId,
    Expression<String>? songId,
    Expression<int>? numberInBook,
    Expression<String>? numberInBookText,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (songbookId != null) 'songbook_id': songbookId,
      if (songId != null) 'song_id': songId,
      if (numberInBook != null) 'number_in_book': numberInBook,
      if (numberInBookText != null) 'number_in_book_text': numberInBookText,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongbookSongsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? songbookId,
    Value<String>? songId,
    Value<int?>? numberInBook,
    Value<String?>? numberInBookText,
    Value<int?>? position,
    Value<int>? rowid,
  }) {
    return SongbookSongsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      songbookId: songbookId ?? this.songbookId,
      songId: songId ?? this.songId,
      numberInBook: numberInBook ?? this.numberInBook,
      numberInBookText: numberInBookText ?? this.numberInBookText,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (songbookId.present) {
      map['songbook_id'] = Variable<String>(songbookId.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (numberInBook.present) {
      map['number_in_book'] = Variable<int>(numberInBook.value);
    }
    if (numberInBookText.present) {
      map['number_in_book_text'] = Variable<String>(numberInBookText.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongbookSongsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('songbookId: $songbookId, ')
          ..write('songId: $songId, ')
          ..write('numberInBook: $numberInBook, ')
          ..write('numberInBookText: $numberInBookText, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LyricLinesTable extends LyricLines
    with TableInfo<$LyricLinesTable, LyricLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LyricLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageIdMeta = const VerificationMeta(
    'languageId',
  );
  @override
  late final GeneratedColumn<String> languageId = GeneratedColumn<String>(
    'language_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stanzaNumberMeta = const VerificationMeta(
    'stanzaNumber',
  );
  @override
  late final GeneratedColumn<int> stanzaNumber = GeneratedColumn<int>(
    'stanza_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineNumberMeta = const VerificationMeta(
    'lineNumber',
  );
  @override
  late final GeneratedColumn<int> lineNumber = GeneratedColumn<int>(
    'line_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineTextMeta = const VerificationMeta(
    'lineText',
  );
  @override
  late final GeneratedColumn<String> lineText = GeneratedColumn<String>(
    'line_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRefrainMeta = const VerificationMeta(
    'isRefrain',
  );
  @override
  late final GeneratedColumn<bool> isRefrain = GeneratedColumn<bool>(
    'is_refrain',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_refrain" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deletedAt,
    id,
    songId,
    languageId,
    stanzaNumber,
    lineNumber,
    lineText,
    isRefrain,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lyric_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<LyricLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('language_id')) {
      context.handle(
        _languageIdMeta,
        languageId.isAcceptableOrUnknown(data['language_id']!, _languageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_languageIdMeta);
    }
    if (data.containsKey('stanza_number')) {
      context.handle(
        _stanzaNumberMeta,
        stanzaNumber.isAcceptableOrUnknown(
          data['stanza_number']!,
          _stanzaNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stanzaNumberMeta);
    }
    if (data.containsKey('line_number')) {
      context.handle(
        _lineNumberMeta,
        lineNumber.isAcceptableOrUnknown(data['line_number']!, _lineNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNumberMeta);
    }
    if (data.containsKey('line_text')) {
      context.handle(
        _lineTextMeta,
        lineText.isAcceptableOrUnknown(data['line_text']!, _lineTextMeta),
      );
    } else if (isInserting) {
      context.missing(_lineTextMeta);
    }
    if (data.containsKey('is_refrain')) {
      context.handle(
        _isRefrainMeta,
        isRefrain.isAcceptableOrUnknown(data['is_refrain']!, _isRefrainMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LyricLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LyricLine(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      languageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_id'],
      )!,
      stanzaNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stanza_number'],
      )!,
      lineNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_number'],
      )!,
      lineText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line_text'],
      )!,
      isRefrain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_refrain'],
      )!,
    );
  }

  @override
  $LyricLinesTable createAlias(String alias) {
    return $LyricLinesTable(attachedDatabase, alias);
  }
}

class LyricLine extends DataClass implements Insertable<LyricLine> {
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String id;
  final String songId;
  final String languageId;

  /// 0 together with [isRefrain] marks the refrain; see docs/DATA_MODEL.md.
  final int stanzaNumber;
  final int lineNumber;
  final String lineText;
  final bool isRefrain;
  const LyricLine({
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.songId,
    required this.languageId,
    required this.stanzaNumber,
    required this.lineNumber,
    required this.lineText,
    required this.isRefrain,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['song_id'] = Variable<String>(songId);
    map['language_id'] = Variable<String>(languageId);
    map['stanza_number'] = Variable<int>(stanzaNumber);
    map['line_number'] = Variable<int>(lineNumber);
    map['line_text'] = Variable<String>(lineText);
    map['is_refrain'] = Variable<bool>(isRefrain);
    return map;
  }

  LyricLinesCompanion toCompanion(bool nullToAbsent) {
    return LyricLinesCompanion(
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      songId: Value(songId),
      languageId: Value(languageId),
      stanzaNumber: Value(stanzaNumber),
      lineNumber: Value(lineNumber),
      lineText: Value(lineText),
      isRefrain: Value(isRefrain),
    );
  }

  factory LyricLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LyricLine(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      songId: serializer.fromJson<String>(json['songId']),
      languageId: serializer.fromJson<String>(json['languageId']),
      stanzaNumber: serializer.fromJson<int>(json['stanzaNumber']),
      lineNumber: serializer.fromJson<int>(json['lineNumber']),
      lineText: serializer.fromJson<String>(json['lineText']),
      isRefrain: serializer.fromJson<bool>(json['isRefrain']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'songId': serializer.toJson<String>(songId),
      'languageId': serializer.toJson<String>(languageId),
      'stanzaNumber': serializer.toJson<int>(stanzaNumber),
      'lineNumber': serializer.toJson<int>(lineNumber),
      'lineText': serializer.toJson<String>(lineText),
      'isRefrain': serializer.toJson<bool>(isRefrain),
    };
  }

  LyricLine copyWith({
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? id,
    String? songId,
    String? languageId,
    int? stanzaNumber,
    int? lineNumber,
    String? lineText,
    bool? isRefrain,
  }) => LyricLine(
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    songId: songId ?? this.songId,
    languageId: languageId ?? this.languageId,
    stanzaNumber: stanzaNumber ?? this.stanzaNumber,
    lineNumber: lineNumber ?? this.lineNumber,
    lineText: lineText ?? this.lineText,
    isRefrain: isRefrain ?? this.isRefrain,
  );
  LyricLine copyWithCompanion(LyricLinesCompanion data) {
    return LyricLine(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      songId: data.songId.present ? data.songId.value : this.songId,
      languageId: data.languageId.present
          ? data.languageId.value
          : this.languageId,
      stanzaNumber: data.stanzaNumber.present
          ? data.stanzaNumber.value
          : this.stanzaNumber,
      lineNumber: data.lineNumber.present
          ? data.lineNumber.value
          : this.lineNumber,
      lineText: data.lineText.present ? data.lineText.value : this.lineText,
      isRefrain: data.isRefrain.present ? data.isRefrain.value : this.isRefrain,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LyricLine(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('languageId: $languageId, ')
          ..write('stanzaNumber: $stanzaNumber, ')
          ..write('lineNumber: $lineNumber, ')
          ..write('lineText: $lineText, ')
          ..write('isRefrain: $isRefrain')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deletedAt,
    id,
    songId,
    languageId,
    stanzaNumber,
    lineNumber,
    lineText,
    isRefrain,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LyricLine &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.songId == this.songId &&
          other.languageId == this.languageId &&
          other.stanzaNumber == this.stanzaNumber &&
          other.lineNumber == this.lineNumber &&
          other.lineText == this.lineText &&
          other.isRefrain == this.isRefrain);
}

class LyricLinesCompanion extends UpdateCompanion<LyricLine> {
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> id;
  final Value<String> songId;
  final Value<String> languageId;
  final Value<int> stanzaNumber;
  final Value<int> lineNumber;
  final Value<String> lineText;
  final Value<bool> isRefrain;
  final Value<int> rowid;
  const LyricLinesCompanion({
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.songId = const Value.absent(),
    this.languageId = const Value.absent(),
    this.stanzaNumber = const Value.absent(),
    this.lineNumber = const Value.absent(),
    this.lineText = const Value.absent(),
    this.isRefrain = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LyricLinesCompanion.insert({
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String id,
    required String songId,
    required String languageId,
    required int stanzaNumber,
    required int lineNumber,
    required String lineText,
    this.isRefrain = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       songId = Value(songId),
       languageId = Value(languageId),
       stanzaNumber = Value(stanzaNumber),
       lineNumber = Value(lineNumber),
       lineText = Value(lineText);
  static Insertable<LyricLine> custom({
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? id,
    Expression<String>? songId,
    Expression<String>? languageId,
    Expression<int>? stanzaNumber,
    Expression<int>? lineNumber,
    Expression<String>? lineText,
    Expression<bool>? isRefrain,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (songId != null) 'song_id': songId,
      if (languageId != null) 'language_id': languageId,
      if (stanzaNumber != null) 'stanza_number': stanzaNumber,
      if (lineNumber != null) 'line_number': lineNumber,
      if (lineText != null) 'line_text': lineText,
      if (isRefrain != null) 'is_refrain': isRefrain,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LyricLinesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? id,
    Value<String>? songId,
    Value<String>? languageId,
    Value<int>? stanzaNumber,
    Value<int>? lineNumber,
    Value<String>? lineText,
    Value<bool>? isRefrain,
    Value<int>? rowid,
  }) {
    return LyricLinesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      songId: songId ?? this.songId,
      languageId: languageId ?? this.languageId,
      stanzaNumber: stanzaNumber ?? this.stanzaNumber,
      lineNumber: lineNumber ?? this.lineNumber,
      lineText: lineText ?? this.lineText,
      isRefrain: isRefrain ?? this.isRefrain,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (languageId.present) {
      map['language_id'] = Variable<String>(languageId.value);
    }
    if (stanzaNumber.present) {
      map['stanza_number'] = Variable<int>(stanzaNumber.value);
    }
    if (lineNumber.present) {
      map['line_number'] = Variable<int>(lineNumber.value);
    }
    if (lineText.present) {
      map['line_text'] = Variable<String>(lineText.value);
    }
    if (isRefrain.present) {
      map['is_refrain'] = Variable<bool>(isRefrain.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LyricLinesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('languageId: $languageId, ')
          ..write('stanzaNumber: $stanzaNumber, ')
          ..write('lineNumber: $lineNumber, ')
          ..write('lineText: $lineText, ')
          ..write('isRefrain: $isRefrain, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongVoicesTable extends SongVoices
    with TableInfo<$SongVoicesTable, SongVoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongVoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voicePartIdMeta = const VerificationMeta(
    'voicePartId',
  );
  @override
  late final GeneratedColumn<String> voicePartId = GeneratedColumn<String>(
    'voice_part_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mp3UrlMeta = const VerificationMeta('mp3Url');
  @override
  late final GeneratedColumn<String> mp3Url = GeneratedColumn<String>(
    'mp3_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deletedAt,
    id,
    songId,
    voicePartId,
    mp3Url,
    durationMs,
    isDefault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'song_voices';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongVoice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('voice_part_id')) {
      context.handle(
        _voicePartIdMeta,
        voicePartId.isAcceptableOrUnknown(
          data['voice_part_id']!,
          _voicePartIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_voicePartIdMeta);
    }
    if (data.containsKey('mp3_url')) {
      context.handle(
        _mp3UrlMeta,
        mp3Url.isAcceptableOrUnknown(data['mp3_url']!, _mp3UrlMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SongVoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongVoice(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      voicePartId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_part_id'],
      )!,
      mp3Url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mp3_url'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $SongVoicesTable createAlias(String alias) {
    return $SongVoicesTable(attachedDatabase, alias);
  }
}

class SongVoice extends DataClass implements Insertable<SongVoice> {
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String id;
  final String songId;
  final String voicePartId;
  final String? mp3Url;
  final int? durationMs;
  final bool isDefault;
  const SongVoice({
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.songId,
    required this.voicePartId,
    this.mp3Url,
    this.durationMs,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['song_id'] = Variable<String>(songId);
    map['voice_part_id'] = Variable<String>(voicePartId);
    if (!nullToAbsent || mp3Url != null) {
      map['mp3_url'] = Variable<String>(mp3Url);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  SongVoicesCompanion toCompanion(bool nullToAbsent) {
    return SongVoicesCompanion(
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      songId: Value(songId),
      voicePartId: Value(voicePartId),
      mp3Url: mp3Url == null && nullToAbsent
          ? const Value.absent()
          : Value(mp3Url),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      isDefault: Value(isDefault),
    );
  }

  factory SongVoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongVoice(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      songId: serializer.fromJson<String>(json['songId']),
      voicePartId: serializer.fromJson<String>(json['voicePartId']),
      mp3Url: serializer.fromJson<String?>(json['mp3Url']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'songId': serializer.toJson<String>(songId),
      'voicePartId': serializer.toJson<String>(voicePartId),
      'mp3Url': serializer.toJson<String?>(mp3Url),
      'durationMs': serializer.toJson<int?>(durationMs),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  SongVoice copyWith({
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? id,
    String? songId,
    String? voicePartId,
    Value<String?> mp3Url = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    bool? isDefault,
  }) => SongVoice(
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    songId: songId ?? this.songId,
    voicePartId: voicePartId ?? this.voicePartId,
    mp3Url: mp3Url.present ? mp3Url.value : this.mp3Url,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    isDefault: isDefault ?? this.isDefault,
  );
  SongVoice copyWithCompanion(SongVoicesCompanion data) {
    return SongVoice(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      songId: data.songId.present ? data.songId.value : this.songId,
      voicePartId: data.voicePartId.present
          ? data.voicePartId.value
          : this.voicePartId,
      mp3Url: data.mp3Url.present ? data.mp3Url.value : this.mp3Url,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongVoice(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('voicePartId: $voicePartId, ')
          ..write('mp3Url: $mp3Url, ')
          ..write('durationMs: $durationMs, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deletedAt,
    id,
    songId,
    voicePartId,
    mp3Url,
    durationMs,
    isDefault,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongVoice &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.songId == this.songId &&
          other.voicePartId == this.voicePartId &&
          other.mp3Url == this.mp3Url &&
          other.durationMs == this.durationMs &&
          other.isDefault == this.isDefault);
}

class SongVoicesCompanion extends UpdateCompanion<SongVoice> {
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> id;
  final Value<String> songId;
  final Value<String> voicePartId;
  final Value<String?> mp3Url;
  final Value<int?> durationMs;
  final Value<bool> isDefault;
  final Value<int> rowid;
  const SongVoicesCompanion({
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.songId = const Value.absent(),
    this.voicePartId = const Value.absent(),
    this.mp3Url = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongVoicesCompanion.insert({
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String id,
    required String songId,
    required String voicePartId,
    this.mp3Url = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       songId = Value(songId),
       voicePartId = Value(voicePartId);
  static Insertable<SongVoice> custom({
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? id,
    Expression<String>? songId,
    Expression<String>? voicePartId,
    Expression<String>? mp3Url,
    Expression<int>? durationMs,
    Expression<bool>? isDefault,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (songId != null) 'song_id': songId,
      if (voicePartId != null) 'voice_part_id': voicePartId,
      if (mp3Url != null) 'mp3_url': mp3Url,
      if (durationMs != null) 'duration_ms': durationMs,
      if (isDefault != null) 'is_default': isDefault,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongVoicesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? id,
    Value<String>? songId,
    Value<String>? voicePartId,
    Value<String?>? mp3Url,
    Value<int?>? durationMs,
    Value<bool>? isDefault,
    Value<int>? rowid,
  }) {
    return SongVoicesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      songId: songId ?? this.songId,
      voicePartId: voicePartId ?? this.voicePartId,
      mp3Url: mp3Url ?? this.mp3Url,
      durationMs: durationMs ?? this.durationMs,
      isDefault: isDefault ?? this.isDefault,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (voicePartId.present) {
      map['voice_part_id'] = Variable<String>(voicePartId.value);
    }
    if (mp3Url.present) {
      map['mp3_url'] = Variable<String>(mp3Url.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongVoicesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('voicePartId: $voicePartId, ')
          ..write('mp3Url: $mp3Url, ')
          ..write('durationMs: $durationMs, ')
          ..write('isDefault: $isDefault, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, Event> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recurrenceRuleMeta = const VerificationMeta(
    'recurrenceRule',
  );
  @override
  late final GeneratedColumn<String> recurrenceRule = GeneratedColumn<String>(
    'recurrence_rule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deletedAt,
    id,
    churchId,
    name,
    eventType,
    recurrenceRule,
    startsAt,
    endsAt,
    location,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<Event> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_churchIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('recurrence_rule')) {
      context.handle(
        _recurrenceRuleMeta,
        recurrenceRule.isAcceptableOrUnknown(
          data['recurrence_rule']!,
          _recurrenceRuleMeta,
        ),
      );
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Event map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Event(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      recurrenceRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_rule'],
      ),
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      ),
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class Event extends DataClass implements Insertable<Event> {
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String id;
  final String churchId;
  final String name;

  /// 'standard' | 'special'
  final String eventType;
  final String? recurrenceRule;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? location;
  const Event({
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.churchId,
    required this.name,
    required this.eventType,
    this.recurrenceRule,
    this.startsAt,
    this.endsAt,
    this.location,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['church_id'] = Variable<String>(churchId);
    map['name'] = Variable<String>(name);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || recurrenceRule != null) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule);
    }
    if (!nullToAbsent || startsAt != null) {
      map['starts_at'] = Variable<DateTime>(startsAt);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<DateTime>(endsAt);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      churchId: Value(churchId),
      name: Value(name),
      eventType: Value(eventType),
      recurrenceRule: recurrenceRule == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceRule),
      startsAt: startsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
    );
  }

  factory Event.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Event(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      churchId: serializer.fromJson<String>(json['churchId']),
      name: serializer.fromJson<String>(json['name']),
      eventType: serializer.fromJson<String>(json['eventType']),
      recurrenceRule: serializer.fromJson<String?>(json['recurrenceRule']),
      startsAt: serializer.fromJson<DateTime?>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime?>(json['endsAt']),
      location: serializer.fromJson<String?>(json['location']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'churchId': serializer.toJson<String>(churchId),
      'name': serializer.toJson<String>(name),
      'eventType': serializer.toJson<String>(eventType),
      'recurrenceRule': serializer.toJson<String?>(recurrenceRule),
      'startsAt': serializer.toJson<DateTime?>(startsAt),
      'endsAt': serializer.toJson<DateTime?>(endsAt),
      'location': serializer.toJson<String?>(location),
    };
  }

  Event copyWith({
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? id,
    String? churchId,
    String? name,
    String? eventType,
    Value<String?> recurrenceRule = const Value.absent(),
    Value<DateTime?> startsAt = const Value.absent(),
    Value<DateTime?> endsAt = const Value.absent(),
    Value<String?> location = const Value.absent(),
  }) => Event(
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    churchId: churchId ?? this.churchId,
    name: name ?? this.name,
    eventType: eventType ?? this.eventType,
    recurrenceRule: recurrenceRule.present
        ? recurrenceRule.value
        : this.recurrenceRule,
    startsAt: startsAt.present ? startsAt.value : this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    location: location.present ? location.value : this.location,
  );
  Event copyWithCompanion(EventsCompanion data) {
    return Event(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      name: data.name.present ? data.name.value : this.name,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      recurrenceRule: data.recurrenceRule.present
          ? data.recurrenceRule.value
          : this.recurrenceRule,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      location: data.location.present ? data.location.value : this.location,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Event(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('name: $name, ')
          ..write('eventType: $eventType, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('location: $location')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deletedAt,
    id,
    churchId,
    name,
    eventType,
    recurrenceRule,
    startsAt,
    endsAt,
    location,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Event &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.churchId == this.churchId &&
          other.name == this.name &&
          other.eventType == this.eventType &&
          other.recurrenceRule == this.recurrenceRule &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.location == this.location);
}

class EventsCompanion extends UpdateCompanion<Event> {
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> id;
  final Value<String> churchId;
  final Value<String> name;
  final Value<String> eventType;
  final Value<String?> recurrenceRule;
  final Value<DateTime?> startsAt;
  final Value<DateTime?> endsAt;
  final Value<String?> location;
  final Value<int> rowid;
  const EventsCompanion({
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.churchId = const Value.absent(),
    this.name = const Value.absent(),
    this.eventType = const Value.absent(),
    this.recurrenceRule = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.location = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String id,
    required String churchId,
    required String name,
    required String eventType,
    this.recurrenceRule = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.location = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       churchId = Value(churchId),
       name = Value(name),
       eventType = Value(eventType);
  static Insertable<Event> custom({
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? id,
    Expression<String>? churchId,
    Expression<String>? name,
    Expression<String>? eventType,
    Expression<String>? recurrenceRule,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<String>? location,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (churchId != null) 'church_id': churchId,
      if (name != null) 'name': name,
      if (eventType != null) 'event_type': eventType,
      if (recurrenceRule != null) 'recurrence_rule': recurrenceRule,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (location != null) 'location': location,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? id,
    Value<String>? churchId,
    Value<String>? name,
    Value<String>? eventType,
    Value<String?>? recurrenceRule,
    Value<DateTime?>? startsAt,
    Value<DateTime?>? endsAt,
    Value<String?>? location,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      churchId: churchId ?? this.churchId,
      name: name ?? this.name,
      eventType: eventType ?? this.eventType,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      location: location ?? this.location,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (recurrenceRule.present) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('name: $name, ')
          ..write('eventType: $eventType, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('location: $location, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventSongbooksTable extends EventSongbooks
    with TableInfo<$EventSongbooksTable, EventSongbook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventSongbooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songbookIdMeta = const VerificationMeta(
    'songbookId',
  );
  @override
  late final GeneratedColumn<String> songbookId = GeneratedColumn<String>(
    'songbook_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deletedAt,
    eventId,
    songbookId,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_songbooks';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventSongbook> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('songbook_id')) {
      context.handle(
        _songbookIdMeta,
        songbookId.isAcceptableOrUnknown(data['songbook_id']!, _songbookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songbookIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, songbookId};
  @override
  EventSongbook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventSongbook(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      songbookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}songbook_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      ),
    );
  }

  @override
  $EventSongbooksTable createAlias(String alias) {
    return $EventSongbooksTable(attachedDatabase, alias);
  }
}

class EventSongbook extends DataClass implements Insertable<EventSongbook> {
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String eventId;
  final String songbookId;
  final int? position;
  const EventSongbook({
    required this.updatedAt,
    this.deletedAt,
    required this.eventId,
    required this.songbookId,
    this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['event_id'] = Variable<String>(eventId);
    map['songbook_id'] = Variable<String>(songbookId);
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<int>(position);
    }
    return map;
  }

  EventSongbooksCompanion toCompanion(bool nullToAbsent) {
    return EventSongbooksCompanion(
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      eventId: Value(eventId),
      songbookId: Value(songbookId),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
    );
  }

  factory EventSongbook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventSongbook(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      eventId: serializer.fromJson<String>(json['eventId']),
      songbookId: serializer.fromJson<String>(json['songbookId']),
      position: serializer.fromJson<int?>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'eventId': serializer.toJson<String>(eventId),
      'songbookId': serializer.toJson<String>(songbookId),
      'position': serializer.toJson<int?>(position),
    };
  }

  EventSongbook copyWith({
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? eventId,
    String? songbookId,
    Value<int?> position = const Value.absent(),
  }) => EventSongbook(
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    eventId: eventId ?? this.eventId,
    songbookId: songbookId ?? this.songbookId,
    position: position.present ? position.value : this.position,
  );
  EventSongbook copyWithCompanion(EventSongbooksCompanion data) {
    return EventSongbook(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      songbookId: data.songbookId.present
          ? data.songbookId.value
          : this.songbookId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventSongbook(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('eventId: $eventId, ')
          ..write('songbookId: $songbookId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, deletedAt, eventId, songbookId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventSongbook &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.eventId == this.eventId &&
          other.songbookId == this.songbookId &&
          other.position == this.position);
}

class EventSongbooksCompanion extends UpdateCompanion<EventSongbook> {
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> eventId;
  final Value<String> songbookId;
  final Value<int?> position;
  final Value<int> rowid;
  const EventSongbooksCompanion({
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.eventId = const Value.absent(),
    this.songbookId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventSongbooksCompanion.insert({
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String eventId,
    required String songbookId,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       eventId = Value(eventId),
       songbookId = Value(songbookId);
  static Insertable<EventSongbook> custom({
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? eventId,
    Expression<String>? songbookId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (eventId != null) 'event_id': eventId,
      if (songbookId != null) 'songbook_id': songbookId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventSongbooksCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? eventId,
    Value<String>? songbookId,
    Value<int?>? position,
    Value<int>? rowid,
  }) {
    return EventSongbooksCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      eventId: eventId ?? this.eventId,
      songbookId: songbookId ?? this.songbookId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (songbookId.present) {
      map['songbook_id'] = Variable<String>(songbookId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventSongbooksCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('eventId: $eventId, ')
          ..write('songbookId: $songbookId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncKeyMeta = const VerificationMeta(
    'syncKey',
  );
  @override
  late final GeneratedColumn<String> syncKey = GeneratedColumn<String>(
    'sync_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<String> lastSyncedAt = GeneratedColumn<String>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [syncKey, lastSyncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sync_key')) {
      context.handle(
        _syncKeyMeta,
        syncKey.isAcceptableOrUnknown(data['sync_key']!, _syncKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_syncKeyMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncKey};
  @override
  SyncState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncState(
      syncKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_key'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_synced_at'],
      ),
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncState extends DataClass implements Insertable<SyncState> {
  final String syncKey;

  /// High-water mark as the raw ISO-8601 timestamp the server sent, NOT a
  /// [DateTime].
  ///
  /// Drift stores DateTime as unix *seconds*, which silently truncated the
  /// microseconds off the cursor. `updated_at > cursor` then re-matched every
  /// row written in that same second, so the client re-downloaded the whole
  /// catalogue on every sync and the delta never converged. Keeping the server's
  /// own string preserves full precision and is what PostgREST wants back in the
  /// filter anyway, so nothing is parsed or formatted in between.
  final String? lastSyncedAt;
  const SyncState({required this.syncKey, this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_key'] = Variable<String>(syncKey);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt);
    }
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      syncKey: Value(syncKey),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
    );
  }

  factory SyncState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncState(
      syncKey: serializer.fromJson<String>(json['syncKey']),
      lastSyncedAt: serializer.fromJson<String?>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncKey': serializer.toJson<String>(syncKey),
      'lastSyncedAt': serializer.toJson<String?>(lastSyncedAt),
    };
  }

  SyncState copyWith({
    String? syncKey,
    Value<String?> lastSyncedAt = const Value.absent(),
  }) => SyncState(
    syncKey: syncKey ?? this.syncKey,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
  );
  SyncState copyWithCompanion(SyncStatesCompanion data) {
    return SyncState(
      syncKey: data.syncKey.present ? data.syncKey.value : this.syncKey,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncState(')
          ..write('syncKey: $syncKey, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(syncKey, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncState &&
          other.syncKey == this.syncKey &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncStatesCompanion extends UpdateCompanion<SyncState> {
  final Value<String> syncKey;
  final Value<String?> lastSyncedAt;
  final Value<int> rowid;
  const SyncStatesCompanion({
    this.syncKey = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    required String syncKey,
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncKey = Value(syncKey);
  static Insertable<SyncState> custom({
    Expression<String>? syncKey,
    Expression<String>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncKey != null) 'sync_key': syncKey,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStatesCompanion copyWith({
    Value<String>? syncKey,
    Value<String?>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return SyncStatesCompanion(
      syncKey: syncKey ?? this.syncKey,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncKey.present) {
      map['sync_key'] = Variable<String>(syncKey.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('syncKey: $syncKey, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavouritesTable extends Favourites
    with TableInfo<$FavouritesTable, Favourite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavouritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [songId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favourites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favourite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {songId};
  @override
  Favourite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favourite(
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavouritesTable createAlias(String alias) {
    return $FavouritesTable(attachedDatabase, alias);
  }
}

class Favourite extends DataClass implements Insertable<Favourite> {
  final String songId;
  final DateTime createdAt;
  const Favourite({required this.songId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['song_id'] = Variable<String>(songId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavouritesCompanion toCompanion(bool nullToAbsent) {
    return FavouritesCompanion(
      songId: Value(songId),
      createdAt: Value(createdAt),
    );
  }

  factory Favourite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favourite(
      songId: serializer.fromJson<String>(json['songId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'songId': serializer.toJson<String>(songId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Favourite copyWith({String? songId, DateTime? createdAt}) => Favourite(
    songId: songId ?? this.songId,
    createdAt: createdAt ?? this.createdAt,
  );
  Favourite copyWithCompanion(FavouritesCompanion data) {
    return Favourite(
      songId: data.songId.present ? data.songId.value : this.songId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favourite(')
          ..write('songId: $songId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(songId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favourite &&
          other.songId == this.songId &&
          other.createdAt == this.createdAt);
}

class FavouritesCompanion extends UpdateCompanion<Favourite> {
  final Value<String> songId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FavouritesCompanion({
    this.songId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavouritesCompanion.insert({
    required String songId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : songId = Value(songId),
       createdAt = Value(createdAt);
  static Insertable<Favourite> custom({
    Expression<String>? songId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (songId != null) 'song_id': songId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavouritesCompanion copyWith({
    Value<String>? songId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FavouritesCompanion(
      songId: songId ?? this.songId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavouritesCompanion(')
          ..write('songId: $songId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentSongsTable extends RecentSongs
    with TableInfo<$RecentSongsTable, RecentSong> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentSongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songbookIdMeta = const VerificationMeta(
    'songbookId',
  );
  @override
  late final GeneratedColumn<String> songbookId = GeneratedColumn<String>(
    'songbook_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _viewedAtMeta = const VerificationMeta(
    'viewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> viewedAt = GeneratedColumn<DateTime>(
    'viewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [songId, songbookId, viewedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentSong> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('songbook_id')) {
      context.handle(
        _songbookIdMeta,
        songbookId.isAcceptableOrUnknown(data['songbook_id']!, _songbookIdMeta),
      );
    }
    if (data.containsKey('viewed_at')) {
      context.handle(
        _viewedAtMeta,
        viewedAt.isAcceptableOrUnknown(data['viewed_at']!, _viewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_viewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {songId};
  @override
  RecentSong map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentSong(
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      songbookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}songbook_id'],
      ),
      viewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}viewed_at'],
      )!,
    );
  }

  @override
  $RecentSongsTable createAlias(String alias) {
    return $RecentSongsTable(attachedDatabase, alias);
  }
}

class RecentSong extends DataClass implements Insertable<RecentSong> {
  final String songId;
  final String? songbookId;
  final DateTime viewedAt;
  const RecentSong({
    required this.songId,
    this.songbookId,
    required this.viewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['song_id'] = Variable<String>(songId);
    if (!nullToAbsent || songbookId != null) {
      map['songbook_id'] = Variable<String>(songbookId);
    }
    map['viewed_at'] = Variable<DateTime>(viewedAt);
    return map;
  }

  RecentSongsCompanion toCompanion(bool nullToAbsent) {
    return RecentSongsCompanion(
      songId: Value(songId),
      songbookId: songbookId == null && nullToAbsent
          ? const Value.absent()
          : Value(songbookId),
      viewedAt: Value(viewedAt),
    );
  }

  factory RecentSong.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentSong(
      songId: serializer.fromJson<String>(json['songId']),
      songbookId: serializer.fromJson<String?>(json['songbookId']),
      viewedAt: serializer.fromJson<DateTime>(json['viewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'songId': serializer.toJson<String>(songId),
      'songbookId': serializer.toJson<String?>(songbookId),
      'viewedAt': serializer.toJson<DateTime>(viewedAt),
    };
  }

  RecentSong copyWith({
    String? songId,
    Value<String?> songbookId = const Value.absent(),
    DateTime? viewedAt,
  }) => RecentSong(
    songId: songId ?? this.songId,
    songbookId: songbookId.present ? songbookId.value : this.songbookId,
    viewedAt: viewedAt ?? this.viewedAt,
  );
  RecentSong copyWithCompanion(RecentSongsCompanion data) {
    return RecentSong(
      songId: data.songId.present ? data.songId.value : this.songId,
      songbookId: data.songbookId.present
          ? data.songbookId.value
          : this.songbookId,
      viewedAt: data.viewedAt.present ? data.viewedAt.value : this.viewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentSong(')
          ..write('songId: $songId, ')
          ..write('songbookId: $songbookId, ')
          ..write('viewedAt: $viewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(songId, songbookId, viewedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentSong &&
          other.songId == this.songId &&
          other.songbookId == this.songbookId &&
          other.viewedAt == this.viewedAt);
}

class RecentSongsCompanion extends UpdateCompanion<RecentSong> {
  final Value<String> songId;
  final Value<String?> songbookId;
  final Value<DateTime> viewedAt;
  final Value<int> rowid;
  const RecentSongsCompanion({
    this.songId = const Value.absent(),
    this.songbookId = const Value.absent(),
    this.viewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentSongsCompanion.insert({
    required String songId,
    this.songbookId = const Value.absent(),
    required DateTime viewedAt,
    this.rowid = const Value.absent(),
  }) : songId = Value(songId),
       viewedAt = Value(viewedAt);
  static Insertable<RecentSong> custom({
    Expression<String>? songId,
    Expression<String>? songbookId,
    Expression<DateTime>? viewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (songId != null) 'song_id': songId,
      if (songbookId != null) 'songbook_id': songbookId,
      if (viewedAt != null) 'viewed_at': viewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentSongsCompanion copyWith({
    Value<String>? songId,
    Value<String?>? songbookId,
    Value<DateTime>? viewedAt,
    Value<int>? rowid,
  }) {
    return RecentSongsCompanion(
      songId: songId ?? this.songId,
      songbookId: songbookId ?? this.songbookId,
      viewedAt: viewedAt ?? this.viewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (songbookId.present) {
      map['songbook_id'] = Variable<String>(songbookId.value);
    }
    if (viewedAt.present) {
      map['viewed_at'] = Variable<DateTime>(viewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentSongsCompanion(')
          ..write('songId: $songId, ')
          ..write('songbookId: $songbookId, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaCachesTable extends MediaCaches
    with TableInfo<$MediaCachesTable, MediaCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _remotePathMeta = const VerificationMeta(
    'remotePath',
  );
  @override
  late final GeneratedColumn<String> remotePath = GeneratedColumn<String>(
    'remote_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    remotePath,
    localPath,
    sizeBytes,
    downloadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_caches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaCache> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('remote_path')) {
      context.handle(
        _remotePathMeta,
        remotePath.isAcceptableOrUnknown(data['remote_path']!, _remotePathMeta),
      );
    } else if (isInserting) {
      context.missing(_remotePathMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {remotePath};
  @override
  MediaCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaCache(
      remotePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_path'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      )!,
    );
  }

  @override
  $MediaCachesTable createAlias(String alias) {
    return $MediaCachesTable(attachedDatabase, alias);
  }
}

class MediaCache extends DataClass implements Insertable<MediaCache> {
  /// Storage object path, e.g. `audio/amazing-grace/full.mp3`.
  final String remotePath;
  final String localPath;
  final int? sizeBytes;
  final DateTime downloadedAt;
  const MediaCache({
    required this.remotePath,
    required this.localPath,
    this.sizeBytes,
    required this.downloadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['remote_path'] = Variable<String>(remotePath);
    map['local_path'] = Variable<String>(localPath);
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    return map;
  }

  MediaCachesCompanion toCompanion(bool nullToAbsent) {
    return MediaCachesCompanion(
      remotePath: Value(remotePath),
      localPath: Value(localPath),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      downloadedAt: Value(downloadedAt),
    );
  }

  factory MediaCache.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaCache(
      remotePath: serializer.fromJson<String>(json['remotePath']),
      localPath: serializer.fromJson<String>(json['localPath']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'remotePath': serializer.toJson<String>(remotePath),
      'localPath': serializer.toJson<String>(localPath),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
    };
  }

  MediaCache copyWith({
    String? remotePath,
    String? localPath,
    Value<int?> sizeBytes = const Value.absent(),
    DateTime? downloadedAt,
  }) => MediaCache(
    remotePath: remotePath ?? this.remotePath,
    localPath: localPath ?? this.localPath,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    downloadedAt: downloadedAt ?? this.downloadedAt,
  );
  MediaCache copyWithCompanion(MediaCachesCompanion data) {
    return MediaCache(
      remotePath: data.remotePath.present
          ? data.remotePath.value
          : this.remotePath,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaCache(')
          ..write('remotePath: $remotePath, ')
          ..write('localPath: $localPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(remotePath, localPath, sizeBytes, downloadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaCache &&
          other.remotePath == this.remotePath &&
          other.localPath == this.localPath &&
          other.sizeBytes == this.sizeBytes &&
          other.downloadedAt == this.downloadedAt);
}

class MediaCachesCompanion extends UpdateCompanion<MediaCache> {
  final Value<String> remotePath;
  final Value<String> localPath;
  final Value<int?> sizeBytes;
  final Value<DateTime> downloadedAt;
  final Value<int> rowid;
  const MediaCachesCompanion({
    this.remotePath = const Value.absent(),
    this.localPath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaCachesCompanion.insert({
    required String remotePath,
    required String localPath,
    this.sizeBytes = const Value.absent(),
    required DateTime downloadedAt,
    this.rowid = const Value.absent(),
  }) : remotePath = Value(remotePath),
       localPath = Value(localPath),
       downloadedAt = Value(downloadedAt);
  static Insertable<MediaCache> custom({
    Expression<String>? remotePath,
    Expression<String>? localPath,
    Expression<int>? sizeBytes,
    Expression<DateTime>? downloadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (remotePath != null) 'remote_path': remotePath,
      if (localPath != null) 'local_path': localPath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaCachesCompanion copyWith({
    Value<String>? remotePath,
    Value<String>? localPath,
    Value<int?>? sizeBytes,
    Value<DateTime>? downloadedAt,
    Value<int>? rowid,
  }) {
    return MediaCachesCompanion(
      remotePath: remotePath ?? this.remotePath,
      localPath: localPath ?? this.localPath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (remotePath.present) {
      map['remote_path'] = Variable<String>(remotePath.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaCachesCompanion(')
          ..write('remotePath: $remotePath, ')
          ..write('localPath: $localPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LanguagesTable languages = $LanguagesTable(this);
  late final $VoicePartsTable voiceParts = $VoicePartsTable(this);
  late final $SongbookTypesTable songbookTypes = $SongbookTypesTable(this);
  late final $SongbooksTable songbooks = $SongbooksTable(this);
  late final $SongsTable songs = $SongsTable(this);
  late final $SongbookSongsTable songbookSongs = $SongbookSongsTable(this);
  late final $LyricLinesTable lyricLines = $LyricLinesTable(this);
  late final $SongVoicesTable songVoices = $SongVoicesTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $EventSongbooksTable eventSongbooks = $EventSongbooksTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final $FavouritesTable favourites = $FavouritesTable(this);
  late final $RecentSongsTable recentSongs = $RecentSongsTable(this);
  late final $MediaCachesTable mediaCaches = $MediaCachesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    languages,
    voiceParts,
    songbookTypes,
    songbooks,
    songs,
    songbookSongs,
    lyricLines,
    songVoices,
    events,
    eventSongbooks,
    syncStates,
    favourites,
    recentSongs,
    mediaCaches,
  ];
}

typedef $$LanguagesTableCreateCompanionBuilder = LanguagesCompanion Function({
  required String id,
  required String code,
  required String name,
  Value<String?> nativeName,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$LanguagesTableUpdateCompanionBuilder = LanguagesCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<String?> nativeName,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$LanguagesTableFilterComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeName => $composableBuilder(
    column: $table.nativeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LanguagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeName => $composableBuilder(
    column: $table.nativeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LanguagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nativeName => $composableBuilder(
    column: $table.nativeName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$LanguagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LanguagesTable,
          Language,
          $$LanguagesTableFilterComposer,
          $$LanguagesTableOrderingComposer,
          $$LanguagesTableAnnotationComposer,
          $$LanguagesTableCreateCompanionBuilder,
          $$LanguagesTableUpdateCompanionBuilder,
          (Language, BaseReferences<_$AppDatabase, $LanguagesTable, Language>),
          Language,
          PrefetchHooks Function()
        > {
  $$LanguagesTableTableManager(_$AppDatabase db, $LanguagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LanguagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LanguagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LanguagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nativeName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LanguagesCompanion(
                id: id,
                code: code,
                name: name,
                nativeName: nativeName,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                Value<String?> nativeName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LanguagesCompanion.insert(
                id: id,
                code: code,
                name: name,
                nativeName: nativeName,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LanguagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LanguagesTable,
      Language,
      $$LanguagesTableFilterComposer,
      $$LanguagesTableOrderingComposer,
      $$LanguagesTableAnnotationComposer,
      $$LanguagesTableCreateCompanionBuilder,
      $$LanguagesTableUpdateCompanionBuilder,
      (Language, BaseReferences<_$AppDatabase, $LanguagesTable, Language>),
      Language,
      PrefetchHooks Function()
    >;
typedef $$VoicePartsTableCreateCompanionBuilder = VoicePartsCompanion Function({
  required String id,
  required String code,
  required String name,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$VoicePartsTableUpdateCompanionBuilder = VoicePartsCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$VoicePartsTableFilterComposer
    extends Composer<_$AppDatabase, $VoicePartsTable> {
  $$VoicePartsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VoicePartsTableOrderingComposer
    extends Composer<_$AppDatabase, $VoicePartsTable> {
  $$VoicePartsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VoicePartsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoicePartsTable> {
  $$VoicePartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$VoicePartsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoicePartsTable,
          VoicePart,
          $$VoicePartsTableFilterComposer,
          $$VoicePartsTableOrderingComposer,
          $$VoicePartsTableAnnotationComposer,
          $$VoicePartsTableCreateCompanionBuilder,
          $$VoicePartsTableUpdateCompanionBuilder,
          (
            VoicePart,
            BaseReferences<_$AppDatabase, $VoicePartsTable, VoicePart>,
          ),
          VoicePart,
          PrefetchHooks Function()
        > {
  $$VoicePartsTableTableManager(_$AppDatabase db, $VoicePartsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoicePartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoicePartsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoicePartsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoicePartsCompanion(
                id: id,
                code: code,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoicePartsCompanion.insert(
                id: id,
                code: code,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VoicePartsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoicePartsTable,
      VoicePart,
      $$VoicePartsTableFilterComposer,
      $$VoicePartsTableOrderingComposer,
      $$VoicePartsTableAnnotationComposer,
      $$VoicePartsTableCreateCompanionBuilder,
      $$VoicePartsTableUpdateCompanionBuilder,
      (VoicePart, BaseReferences<_$AppDatabase, $VoicePartsTable, VoicePart>),
      VoicePart,
      PrefetchHooks Function()
    >;
typedef $$SongbookTypesTableCreateCompanionBuilder =
    SongbookTypesCompanion Function({
      required String id,
      required String code,
      required String name,
      Value<int> rowid,
    });
typedef $$SongbookTypesTableUpdateCompanionBuilder =
    SongbookTypesCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> name,
      Value<int> rowid,
    });

class $$SongbookTypesTableFilterComposer
    extends Composer<_$AppDatabase, $SongbookTypesTable> {
  $$SongbookTypesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongbookTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $SongbookTypesTable> {
  $$SongbookTypesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongbookTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongbookTypesTable> {
  $$SongbookTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$SongbookTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongbookTypesTable,
          SongbookType,
          $$SongbookTypesTableFilterComposer,
          $$SongbookTypesTableOrderingComposer,
          $$SongbookTypesTableAnnotationComposer,
          $$SongbookTypesTableCreateCompanionBuilder,
          $$SongbookTypesTableUpdateCompanionBuilder,
          (
            SongbookType,
            BaseReferences<_$AppDatabase, $SongbookTypesTable, SongbookType>,
          ),
          SongbookType,
          PrefetchHooks Function()
        > {
  $$SongbookTypesTableTableManager(_$AppDatabase db, $SongbookTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongbookTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongbookTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongbookTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongbookTypesCompanion(
                id: id,
                code: code,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => SongbookTypesCompanion.insert(
                id: id,
                code: code,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongbookTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongbookTypesTable,
      SongbookType,
      $$SongbookTypesTableFilterComposer,
      $$SongbookTypesTableOrderingComposer,
      $$SongbookTypesTableAnnotationComposer,
      $$SongbookTypesTableCreateCompanionBuilder,
      $$SongbookTypesTableUpdateCompanionBuilder,
      (
        SongbookType,
        BaseReferences<_$AppDatabase, $SongbookTypesTable, SongbookType>,
      ),
      SongbookType,
      PrefetchHooks Function()
    >;
typedef $$SongbooksTableCreateCompanionBuilder = SongbooksCompanion Function({
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String id,
  Value<String?> churchId,
  required String songbookTypeId,
  Value<String?> ownerCommunityId,
  required String friendlyName,
  Value<String?> description,
  Value<String?> coverUrl,
  Value<bool> isPublic,
  Value<bool> isDefaultHymnal,
  Value<int> rowid,
});
typedef $$SongbooksTableUpdateCompanionBuilder = SongbooksCompanion Function({
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> id,
  Value<String?> churchId,
  Value<String> songbookTypeId,
  Value<String?> ownerCommunityId,
  Value<String> friendlyName,
  Value<String?> description,
  Value<String?> coverUrl,
  Value<bool> isPublic,
  Value<bool> isDefaultHymnal,
  Value<int> rowid,
});

class $$SongbooksTableFilterComposer
    extends Composer<_$AppDatabase, $SongbooksTable> {
  $$SongbooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songbookTypeId => $composableBuilder(
    column: $table.songbookTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerCommunityId => $composableBuilder(
    column: $table.ownerCommunityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get friendlyName => $composableBuilder(
    column: $table.friendlyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefaultHymnal => $composableBuilder(
    column: $table.isDefaultHymnal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongbooksTableOrderingComposer
    extends Composer<_$AppDatabase, $SongbooksTable> {
  $$SongbooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songbookTypeId => $composableBuilder(
    column: $table.songbookTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerCommunityId => $composableBuilder(
    column: $table.ownerCommunityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get friendlyName => $composableBuilder(
    column: $table.friendlyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefaultHymnal => $composableBuilder(
    column: $table.isDefaultHymnal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongbooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongbooksTable> {
  $$SongbooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get songbookTypeId => $composableBuilder(
    column: $table.songbookTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerCommunityId => $composableBuilder(
    column: $table.ownerCommunityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get friendlyName => $composableBuilder(
    column: $table.friendlyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<bool> get isPublic =>
      $composableBuilder(column: $table.isPublic, builder: (column) => column);

  GeneratedColumn<bool> get isDefaultHymnal => $composableBuilder(
    column: $table.isDefaultHymnal,
    builder: (column) => column,
  );
}

class $$SongbooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongbooksTable,
          Songbook,
          $$SongbooksTableFilterComposer,
          $$SongbooksTableOrderingComposer,
          $$SongbooksTableAnnotationComposer,
          $$SongbooksTableCreateCompanionBuilder,
          $$SongbooksTableUpdateCompanionBuilder,
          (Songbook, BaseReferences<_$AppDatabase, $SongbooksTable, Songbook>),
          Songbook,
          PrefetchHooks Function()
        > {
  $$SongbooksTableTableManager(_$AppDatabase db, $SongbooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongbooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongbooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongbooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> churchId = const Value.absent(),
                Value<String> songbookTypeId = const Value.absent(),
                Value<String?> ownerCommunityId = const Value.absent(),
                Value<String> friendlyName = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<bool> isPublic = const Value.absent(),
                Value<bool> isDefaultHymnal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongbooksCompanion(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                churchId: churchId,
                songbookTypeId: songbookTypeId,
                ownerCommunityId: ownerCommunityId,
                friendlyName: friendlyName,
                description: description,
                coverUrl: coverUrl,
                isPublic: isPublic,
                isDefaultHymnal: isDefaultHymnal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String id,
                Value<String?> churchId = const Value.absent(),
                required String songbookTypeId,
                Value<String?> ownerCommunityId = const Value.absent(),
                required String friendlyName,
                Value<String?> description = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<bool> isPublic = const Value.absent(),
                Value<bool> isDefaultHymnal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongbooksCompanion.insert(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                churchId: churchId,
                songbookTypeId: songbookTypeId,
                ownerCommunityId: ownerCommunityId,
                friendlyName: friendlyName,
                description: description,
                coverUrl: coverUrl,
                isPublic: isPublic,
                isDefaultHymnal: isDefaultHymnal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongbooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongbooksTable,
      Songbook,
      $$SongbooksTableFilterComposer,
      $$SongbooksTableOrderingComposer,
      $$SongbooksTableAnnotationComposer,
      $$SongbooksTableCreateCompanionBuilder,
      $$SongbooksTableUpdateCompanionBuilder,
      (Songbook, BaseReferences<_$AppDatabase, $SongbooksTable, Songbook>),
      Songbook,
      PrefetchHooks Function()
    >;
typedef $$SongsTableCreateCompanionBuilder = SongsCompanion Function({
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String id,
  Value<String?> churchId,
  Value<int?> canonicalNumber,
  Value<String?> userAssignedNumber,
  required String title,
  required String titleNormalized,
  Value<String?> genre,
  Value<String?> category,
  Value<String?> keySignature,
  Value<int?> tempoBpm,
  Value<String?> timeSignature,
  Value<String?> scorePdfUrl,
  Value<int> rowid,
});
typedef $$SongsTableUpdateCompanionBuilder = SongsCompanion Function({
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> id,
  Value<String?> churchId,
  Value<int?> canonicalNumber,
  Value<String?> userAssignedNumber,
  Value<String> title,
  Value<String> titleNormalized,
  Value<String?> genre,
  Value<String?> category,
  Value<String?> keySignature,
  Value<int?> tempoBpm,
  Value<String?> timeSignature,
  Value<String?> scorePdfUrl,
  Value<int> rowid,
});

class $$SongsTableFilterComposer extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get canonicalNumber => $composableBuilder(
    column: $table.canonicalNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAssignedNumber => $composableBuilder(
    column: $table.userAssignedNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleNormalized => $composableBuilder(
    column: $table.titleNormalized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keySignature => $composableBuilder(
    column: $table.keySignature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tempoBpm => $composableBuilder(
    column: $table.tempoBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeSignature => $composableBuilder(
    column: $table.timeSignature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scorePdfUrl => $composableBuilder(
    column: $table.scorePdfUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongsTableOrderingComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get canonicalNumber => $composableBuilder(
    column: $table.canonicalNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAssignedNumber => $composableBuilder(
    column: $table.userAssignedNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleNormalized => $composableBuilder(
    column: $table.titleNormalized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keySignature => $composableBuilder(
    column: $table.keySignature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tempoBpm => $composableBuilder(
    column: $table.tempoBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeSignature => $composableBuilder(
    column: $table.timeSignature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scorePdfUrl => $composableBuilder(
    column: $table.scorePdfUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<int> get canonicalNumber => $composableBuilder(
    column: $table.canonicalNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAssignedNumber => $composableBuilder(
    column: $table.userAssignedNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get titleNormalized => $composableBuilder(
    column: $table.titleNormalized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get keySignature => $composableBuilder(
    column: $table.keySignature,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tempoBpm =>
      $composableBuilder(column: $table.tempoBpm, builder: (column) => column);

  GeneratedColumn<String> get timeSignature => $composableBuilder(
    column: $table.timeSignature,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scorePdfUrl => $composableBuilder(
    column: $table.scorePdfUrl,
    builder: (column) => column,
  );
}

class $$SongsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongsTable,
          Song,
          $$SongsTableFilterComposer,
          $$SongsTableOrderingComposer,
          $$SongsTableAnnotationComposer,
          $$SongsTableCreateCompanionBuilder,
          $$SongsTableUpdateCompanionBuilder,
          (Song, BaseReferences<_$AppDatabase, $SongsTable, Song>),
          Song,
          PrefetchHooks Function()
        > {
  $$SongsTableTableManager(_$AppDatabase db, $SongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> churchId = const Value.absent(),
                Value<int?> canonicalNumber = const Value.absent(),
                Value<String?> userAssignedNumber = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> titleNormalized = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> keySignature = const Value.absent(),
                Value<int?> tempoBpm = const Value.absent(),
                Value<String?> timeSignature = const Value.absent(),
                Value<String?> scorePdfUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                churchId: churchId,
                canonicalNumber: canonicalNumber,
                userAssignedNumber: userAssignedNumber,
                title: title,
                titleNormalized: titleNormalized,
                genre: genre,
                category: category,
                keySignature: keySignature,
                tempoBpm: tempoBpm,
                timeSignature: timeSignature,
                scorePdfUrl: scorePdfUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String id,
                Value<String?> churchId = const Value.absent(),
                Value<int?> canonicalNumber = const Value.absent(),
                Value<String?> userAssignedNumber = const Value.absent(),
                required String title,
                required String titleNormalized,
                Value<String?> genre = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> keySignature = const Value.absent(),
                Value<int?> tempoBpm = const Value.absent(),
                Value<String?> timeSignature = const Value.absent(),
                Value<String?> scorePdfUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion.insert(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                churchId: churchId,
                canonicalNumber: canonicalNumber,
                userAssignedNumber: userAssignedNumber,
                title: title,
                titleNormalized: titleNormalized,
                genre: genre,
                category: category,
                keySignature: keySignature,
                tempoBpm: tempoBpm,
                timeSignature: timeSignature,
                scorePdfUrl: scorePdfUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongsTable,
      Song,
      $$SongsTableFilterComposer,
      $$SongsTableOrderingComposer,
      $$SongsTableAnnotationComposer,
      $$SongsTableCreateCompanionBuilder,
      $$SongsTableUpdateCompanionBuilder,
      (Song, BaseReferences<_$AppDatabase, $SongsTable, Song>),
      Song,
      PrefetchHooks Function()
    >;
typedef $$SongbookSongsTableCreateCompanionBuilder =
    SongbookSongsCompanion Function({
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String songbookId,
      required String songId,
      Value<int?> numberInBook,
      Value<String?> numberInBookText,
      Value<int?> position,
      Value<int> rowid,
    });
typedef $$SongbookSongsTableUpdateCompanionBuilder =
    SongbookSongsCompanion Function({
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> songbookId,
      Value<String> songId,
      Value<int?> numberInBook,
      Value<String?> numberInBookText,
      Value<int?> position,
      Value<int> rowid,
    });

class $$SongbookSongsTableFilterComposer
    extends Composer<_$AppDatabase, $SongbookSongsTable> {
  $$SongbookSongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numberInBook => $composableBuilder(
    column: $table.numberInBook,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numberInBookText => $composableBuilder(
    column: $table.numberInBookText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongbookSongsTableOrderingComposer
    extends Composer<_$AppDatabase, $SongbookSongsTable> {
  $$SongbookSongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numberInBook => $composableBuilder(
    column: $table.numberInBook,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numberInBookText => $composableBuilder(
    column: $table.numberInBookText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongbookSongsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongbookSongsTable> {
  $$SongbookSongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<int> get numberInBook => $composableBuilder(
    column: $table.numberInBook,
    builder: (column) => column,
  );

  GeneratedColumn<String> get numberInBookText => $composableBuilder(
    column: $table.numberInBookText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$SongbookSongsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongbookSongsTable,
          SongbookSong,
          $$SongbookSongsTableFilterComposer,
          $$SongbookSongsTableOrderingComposer,
          $$SongbookSongsTableAnnotationComposer,
          $$SongbookSongsTableCreateCompanionBuilder,
          $$SongbookSongsTableUpdateCompanionBuilder,
          (
            SongbookSong,
            BaseReferences<_$AppDatabase, $SongbookSongsTable, SongbookSong>,
          ),
          SongbookSong,
          PrefetchHooks Function()
        > {
  $$SongbookSongsTableTableManager(_$AppDatabase db, $SongbookSongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongbookSongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongbookSongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongbookSongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> songbookId = const Value.absent(),
                Value<String> songId = const Value.absent(),
                Value<int?> numberInBook = const Value.absent(),
                Value<String?> numberInBookText = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongbookSongsCompanion(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                songbookId: songbookId,
                songId: songId,
                numberInBook: numberInBook,
                numberInBookText: numberInBookText,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String songbookId,
                required String songId,
                Value<int?> numberInBook = const Value.absent(),
                Value<String?> numberInBookText = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongbookSongsCompanion.insert(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                songbookId: songbookId,
                songId: songId,
                numberInBook: numberInBook,
                numberInBookText: numberInBookText,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongbookSongsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongbookSongsTable,
      SongbookSong,
      $$SongbookSongsTableFilterComposer,
      $$SongbookSongsTableOrderingComposer,
      $$SongbookSongsTableAnnotationComposer,
      $$SongbookSongsTableCreateCompanionBuilder,
      $$SongbookSongsTableUpdateCompanionBuilder,
      (
        SongbookSong,
        BaseReferences<_$AppDatabase, $SongbookSongsTable, SongbookSong>,
      ),
      SongbookSong,
      PrefetchHooks Function()
    >;
typedef $$LyricLinesTableCreateCompanionBuilder = LyricLinesCompanion Function({
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String id,
  required String songId,
  required String languageId,
  required int stanzaNumber,
  required int lineNumber,
  required String lineText,
  Value<bool> isRefrain,
  Value<int> rowid,
});
typedef $$LyricLinesTableUpdateCompanionBuilder = LyricLinesCompanion Function({
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> id,
  Value<String> songId,
  Value<String> languageId,
  Value<int> stanzaNumber,
  Value<int> lineNumber,
  Value<String> lineText,
  Value<bool> isRefrain,
  Value<int> rowid,
});

class $$LyricLinesTableFilterComposer
    extends Composer<_$AppDatabase, $LyricLinesTable> {
  $$LyricLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageId => $composableBuilder(
    column: $table.languageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stanzaNumber => $composableBuilder(
    column: $table.stanzaNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineNumber => $composableBuilder(
    column: $table.lineNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lineText => $composableBuilder(
    column: $table.lineText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRefrain => $composableBuilder(
    column: $table.isRefrain,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LyricLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $LyricLinesTable> {
  $$LyricLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageId => $composableBuilder(
    column: $table.languageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stanzaNumber => $composableBuilder(
    column: $table.stanzaNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineNumber => $composableBuilder(
    column: $table.lineNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lineText => $composableBuilder(
    column: $table.lineText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRefrain => $composableBuilder(
    column: $table.isRefrain,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LyricLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LyricLinesTable> {
  $$LyricLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get languageId => $composableBuilder(
    column: $table.languageId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stanzaNumber => $composableBuilder(
    column: $table.stanzaNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineNumber => $composableBuilder(
    column: $table.lineNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lineText =>
      $composableBuilder(column: $table.lineText, builder: (column) => column);

  GeneratedColumn<bool> get isRefrain =>
      $composableBuilder(column: $table.isRefrain, builder: (column) => column);
}

class $$LyricLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LyricLinesTable,
          LyricLine,
          $$LyricLinesTableFilterComposer,
          $$LyricLinesTableOrderingComposer,
          $$LyricLinesTableAnnotationComposer,
          $$LyricLinesTableCreateCompanionBuilder,
          $$LyricLinesTableUpdateCompanionBuilder,
          (
            LyricLine,
            BaseReferences<_$AppDatabase, $LyricLinesTable, LyricLine>,
          ),
          LyricLine,
          PrefetchHooks Function()
        > {
  $$LyricLinesTableTableManager(_$AppDatabase db, $LyricLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LyricLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LyricLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LyricLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> songId = const Value.absent(),
                Value<String> languageId = const Value.absent(),
                Value<int> stanzaNumber = const Value.absent(),
                Value<int> lineNumber = const Value.absent(),
                Value<String> lineText = const Value.absent(),
                Value<bool> isRefrain = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LyricLinesCompanion(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                songId: songId,
                languageId: languageId,
                stanzaNumber: stanzaNumber,
                lineNumber: lineNumber,
                lineText: lineText,
                isRefrain: isRefrain,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String id,
                required String songId,
                required String languageId,
                required int stanzaNumber,
                required int lineNumber,
                required String lineText,
                Value<bool> isRefrain = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LyricLinesCompanion.insert(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                songId: songId,
                languageId: languageId,
                stanzaNumber: stanzaNumber,
                lineNumber: lineNumber,
                lineText: lineText,
                isRefrain: isRefrain,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LyricLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LyricLinesTable,
      LyricLine,
      $$LyricLinesTableFilterComposer,
      $$LyricLinesTableOrderingComposer,
      $$LyricLinesTableAnnotationComposer,
      $$LyricLinesTableCreateCompanionBuilder,
      $$LyricLinesTableUpdateCompanionBuilder,
      (LyricLine, BaseReferences<_$AppDatabase, $LyricLinesTable, LyricLine>),
      LyricLine,
      PrefetchHooks Function()
    >;
typedef $$SongVoicesTableCreateCompanionBuilder = SongVoicesCompanion Function({
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String id,
  required String songId,
  required String voicePartId,
  Value<String?> mp3Url,
  Value<int?> durationMs,
  Value<bool> isDefault,
  Value<int> rowid,
});
typedef $$SongVoicesTableUpdateCompanionBuilder = SongVoicesCompanion Function({
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> id,
  Value<String> songId,
  Value<String> voicePartId,
  Value<String?> mp3Url,
  Value<int?> durationMs,
  Value<bool> isDefault,
  Value<int> rowid,
});

class $$SongVoicesTableFilterComposer
    extends Composer<_$AppDatabase, $SongVoicesTable> {
  $$SongVoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voicePartId => $composableBuilder(
    column: $table.voicePartId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mp3Url => $composableBuilder(
    column: $table.mp3Url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongVoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $SongVoicesTable> {
  $$SongVoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voicePartId => $composableBuilder(
    column: $table.voicePartId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mp3Url => $composableBuilder(
    column: $table.mp3Url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongVoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongVoicesTable> {
  $$SongVoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get voicePartId => $composableBuilder(
    column: $table.voicePartId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mp3Url =>
      $composableBuilder(column: $table.mp3Url, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);
}

class $$SongVoicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongVoicesTable,
          SongVoice,
          $$SongVoicesTableFilterComposer,
          $$SongVoicesTableOrderingComposer,
          $$SongVoicesTableAnnotationComposer,
          $$SongVoicesTableCreateCompanionBuilder,
          $$SongVoicesTableUpdateCompanionBuilder,
          (
            SongVoice,
            BaseReferences<_$AppDatabase, $SongVoicesTable, SongVoice>,
          ),
          SongVoice,
          PrefetchHooks Function()
        > {
  $$SongVoicesTableTableManager(_$AppDatabase db, $SongVoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongVoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongVoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongVoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> songId = const Value.absent(),
                Value<String> voicePartId = const Value.absent(),
                Value<String?> mp3Url = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongVoicesCompanion(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                songId: songId,
                voicePartId: voicePartId,
                mp3Url: mp3Url,
                durationMs: durationMs,
                isDefault: isDefault,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String id,
                required String songId,
                required String voicePartId,
                Value<String?> mp3Url = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongVoicesCompanion.insert(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                songId: songId,
                voicePartId: voicePartId,
                mp3Url: mp3Url,
                durationMs: durationMs,
                isDefault: isDefault,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongVoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongVoicesTable,
      SongVoice,
      $$SongVoicesTableFilterComposer,
      $$SongVoicesTableOrderingComposer,
      $$SongVoicesTableAnnotationComposer,
      $$SongVoicesTableCreateCompanionBuilder,
      $$SongVoicesTableUpdateCompanionBuilder,
      (SongVoice, BaseReferences<_$AppDatabase, $SongVoicesTable, SongVoice>),
      SongVoice,
      PrefetchHooks Function()
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String id,
  required String churchId,
  required String name,
  required String eventType,
  Value<String?> recurrenceRule,
  Value<DateTime?> startsAt,
  Value<DateTime?> endsAt,
  Value<String?> location,
  Value<int> rowid,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> id,
  Value<String> churchId,
  Value<String> name,
  Value<String> eventType,
  Value<String?> recurrenceRule,
  Value<DateTime?> startsAt,
  Value<DateTime?> endsAt,
  Value<String?> location,
  Value<int> rowid,
});

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceRule => $composableBuilder(
    column: $table.recurrenceRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceRule => $composableBuilder(
    column: $table.recurrenceRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get recurrenceRule => $composableBuilder(
    column: $table.recurrenceRule,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          Event,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (Event, BaseReferences<_$AppDatabase, $EventsTable, Event>),
          Event,
          PrefetchHooks Function()
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> churchId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> recurrenceRule = const Value.absent(),
                Value<DateTime?> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                churchId: churchId,
                name: name,
                eventType: eventType,
                recurrenceRule: recurrenceRule,
                startsAt: startsAt,
                endsAt: endsAt,
                location: location,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String id,
                required String churchId,
                required String name,
                required String eventType,
                Value<String?> recurrenceRule = const Value.absent(),
                Value<DateTime?> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                churchId: churchId,
                name: name,
                eventType: eventType,
                recurrenceRule: recurrenceRule,
                startsAt: startsAt,
                endsAt: endsAt,
                location: location,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      Event,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (Event, BaseReferences<_$AppDatabase, $EventsTable, Event>),
      Event,
      PrefetchHooks Function()
    >;
typedef $$EventSongbooksTableCreateCompanionBuilder =
    EventSongbooksCompanion Function({
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String eventId,
      required String songbookId,
      Value<int?> position,
      Value<int> rowid,
    });
typedef $$EventSongbooksTableUpdateCompanionBuilder =
    EventSongbooksCompanion Function({
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> eventId,
      Value<String> songbookId,
      Value<int?> position,
      Value<int> rowid,
    });

class $$EventSongbooksTableFilterComposer
    extends Composer<_$AppDatabase, $EventSongbooksTable> {
  $$EventSongbooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventSongbooksTableOrderingComposer
    extends Composer<_$AppDatabase, $EventSongbooksTable> {
  $$EventSongbooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventSongbooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventSongbooksTable> {
  $$EventSongbooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$EventSongbooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventSongbooksTable,
          EventSongbook,
          $$EventSongbooksTableFilterComposer,
          $$EventSongbooksTableOrderingComposer,
          $$EventSongbooksTableAnnotationComposer,
          $$EventSongbooksTableCreateCompanionBuilder,
          $$EventSongbooksTableUpdateCompanionBuilder,
          (
            EventSongbook,
            BaseReferences<_$AppDatabase, $EventSongbooksTable, EventSongbook>,
          ),
          EventSongbook,
          PrefetchHooks Function()
        > {
  $$EventSongbooksTableTableManager(
    _$AppDatabase db,
    $EventSongbooksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventSongbooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventSongbooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventSongbooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> songbookId = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventSongbooksCompanion(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                eventId: eventId,
                songbookId: songbookId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String eventId,
                required String songbookId,
                Value<int?> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventSongbooksCompanion.insert(
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                eventId: eventId,
                songbookId: songbookId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventSongbooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventSongbooksTable,
      EventSongbook,
      $$EventSongbooksTableFilterComposer,
      $$EventSongbooksTableOrderingComposer,
      $$EventSongbooksTableAnnotationComposer,
      $$EventSongbooksTableCreateCompanionBuilder,
      $$EventSongbooksTableUpdateCompanionBuilder,
      (
        EventSongbook,
        BaseReferences<_$AppDatabase, $EventSongbooksTable, EventSongbook>,
      ),
      EventSongbook,
      PrefetchHooks Function()
    >;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  required String syncKey,
  Value<String?> lastSyncedAt,
  Value<int> rowid,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<String> syncKey,
  Value<String?> lastSyncedAt,
  Value<int> rowid,
});

class $$SyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncKey => $composableBuilder(
    column: $table.syncKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncKey => $composableBuilder(
    column: $table.syncKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncKey =>
      $composableBuilder(column: $table.syncKey, builder: (column) => column);

  GeneratedColumn<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStatesTable,
          SyncState,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncState,
            BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>,
          ),
          SyncState,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$AppDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> syncKey = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion(
                syncKey: syncKey,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncKey,
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion.insert(
                syncKey: syncKey,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStatesTable,
      SyncState,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (SyncState, BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>),
      SyncState,
      PrefetchHooks Function()
    >;
typedef $$FavouritesTableCreateCompanionBuilder = FavouritesCompanion Function({
  required String songId,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$FavouritesTableUpdateCompanionBuilder = FavouritesCompanion Function({
  Value<String> songId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$FavouritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavouritesTable> {
  $$FavouritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavouritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavouritesTable> {
  $$FavouritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavouritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavouritesTable> {
  $$FavouritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FavouritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavouritesTable,
          Favourite,
          $$FavouritesTableFilterComposer,
          $$FavouritesTableOrderingComposer,
          $$FavouritesTableAnnotationComposer,
          $$FavouritesTableCreateCompanionBuilder,
          $$FavouritesTableUpdateCompanionBuilder,
          (
            Favourite,
            BaseReferences<_$AppDatabase, $FavouritesTable, Favourite>,
          ),
          Favourite,
          PrefetchHooks Function()
        > {
  $$FavouritesTableTableManager(_$AppDatabase db, $FavouritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavouritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavouritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavouritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> songId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavouritesCompanion(
                songId: songId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String songId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FavouritesCompanion.insert(
                songId: songId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavouritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavouritesTable,
      Favourite,
      $$FavouritesTableFilterComposer,
      $$FavouritesTableOrderingComposer,
      $$FavouritesTableAnnotationComposer,
      $$FavouritesTableCreateCompanionBuilder,
      $$FavouritesTableUpdateCompanionBuilder,
      (Favourite, BaseReferences<_$AppDatabase, $FavouritesTable, Favourite>),
      Favourite,
      PrefetchHooks Function()
    >;
typedef $$RecentSongsTableCreateCompanionBuilder =
    RecentSongsCompanion Function({
      required String songId,
      Value<String?> songbookId,
      required DateTime viewedAt,
      Value<int> rowid,
    });
typedef $$RecentSongsTableUpdateCompanionBuilder =
    RecentSongsCompanion Function({
      Value<String> songId,
      Value<String?> songbookId,
      Value<DateTime> viewedAt,
      Value<int> rowid,
    });

class $$RecentSongsTableFilterComposer
    extends Composer<_$AppDatabase, $RecentSongsTable> {
  $$RecentSongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentSongsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentSongsTable> {
  $$RecentSongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentSongsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentSongsTable> {
  $$RecentSongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get songbookId => $composableBuilder(
    column: $table.songbookId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get viewedAt =>
      $composableBuilder(column: $table.viewedAt, builder: (column) => column);
}

class $$RecentSongsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentSongsTable,
          RecentSong,
          $$RecentSongsTableFilterComposer,
          $$RecentSongsTableOrderingComposer,
          $$RecentSongsTableAnnotationComposer,
          $$RecentSongsTableCreateCompanionBuilder,
          $$RecentSongsTableUpdateCompanionBuilder,
          (
            RecentSong,
            BaseReferences<_$AppDatabase, $RecentSongsTable, RecentSong>,
          ),
          RecentSong,
          PrefetchHooks Function()
        > {
  $$RecentSongsTableTableManager(_$AppDatabase db, $RecentSongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentSongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentSongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentSongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> songId = const Value.absent(),
                Value<String?> songbookId = const Value.absent(),
                Value<DateTime> viewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentSongsCompanion(
                songId: songId,
                songbookId: songbookId,
                viewedAt: viewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String songId,
                Value<String?> songbookId = const Value.absent(),
                required DateTime viewedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentSongsCompanion.insert(
                songId: songId,
                songbookId: songbookId,
                viewedAt: viewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentSongsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentSongsTable,
      RecentSong,
      $$RecentSongsTableFilterComposer,
      $$RecentSongsTableOrderingComposer,
      $$RecentSongsTableAnnotationComposer,
      $$RecentSongsTableCreateCompanionBuilder,
      $$RecentSongsTableUpdateCompanionBuilder,
      (
        RecentSong,
        BaseReferences<_$AppDatabase, $RecentSongsTable, RecentSong>,
      ),
      RecentSong,
      PrefetchHooks Function()
    >;
typedef $$MediaCachesTableCreateCompanionBuilder =
    MediaCachesCompanion Function({
      required String remotePath,
      required String localPath,
      Value<int?> sizeBytes,
      required DateTime downloadedAt,
      Value<int> rowid,
    });
typedef $$MediaCachesTableUpdateCompanionBuilder =
    MediaCachesCompanion Function({
      Value<String> remotePath,
      Value<String> localPath,
      Value<int?> sizeBytes,
      Value<DateTime> downloadedAt,
      Value<int> rowid,
    });

class $$MediaCachesTableFilterComposer
    extends Composer<_$AppDatabase, $MediaCachesTable> {
  $$MediaCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MediaCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaCachesTable> {
  $$MediaCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaCachesTable> {
  $$MediaCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );
}

class $$MediaCachesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaCachesTable,
          MediaCache,
          $$MediaCachesTableFilterComposer,
          $$MediaCachesTableOrderingComposer,
          $$MediaCachesTableAnnotationComposer,
          $$MediaCachesTableCreateCompanionBuilder,
          $$MediaCachesTableUpdateCompanionBuilder,
          (
            MediaCache,
            BaseReferences<_$AppDatabase, $MediaCachesTable, MediaCache>,
          ),
          MediaCache,
          PrefetchHooks Function()
        > {
  $$MediaCachesTableTableManager(_$AppDatabase db, $MediaCachesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> remotePath = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaCachesCompanion(
                remotePath: remotePath,
                localPath: localPath,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String remotePath,
                required String localPath,
                Value<int?> sizeBytes = const Value.absent(),
                required DateTime downloadedAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaCachesCompanion.insert(
                remotePath: remotePath,
                localPath: localPath,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MediaCachesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaCachesTable,
      MediaCache,
      $$MediaCachesTableFilterComposer,
      $$MediaCachesTableOrderingComposer,
      $$MediaCachesTableAnnotationComposer,
      $$MediaCachesTableCreateCompanionBuilder,
      $$MediaCachesTableUpdateCompanionBuilder,
      (
        MediaCache,
        BaseReferences<_$AppDatabase, $MediaCachesTable, MediaCache>,
      ),
      MediaCache,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LanguagesTableTableManager get languages =>
      $$LanguagesTableTableManager(_db, _db.languages);
  $$VoicePartsTableTableManager get voiceParts =>
      $$VoicePartsTableTableManager(_db, _db.voiceParts);
  $$SongbookTypesTableTableManager get songbookTypes =>
      $$SongbookTypesTableTableManager(_db, _db.songbookTypes);
  $$SongbooksTableTableManager get songbooks =>
      $$SongbooksTableTableManager(_db, _db.songbooks);
  $$SongsTableTableManager get songs =>
      $$SongsTableTableManager(_db, _db.songs);
  $$SongbookSongsTableTableManager get songbookSongs =>
      $$SongbookSongsTableTableManager(_db, _db.songbookSongs);
  $$LyricLinesTableTableManager get lyricLines =>
      $$LyricLinesTableTableManager(_db, _db.lyricLines);
  $$SongVoicesTableTableManager get songVoices =>
      $$SongVoicesTableTableManager(_db, _db.songVoices);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$EventSongbooksTableTableManager get eventSongbooks =>
      $$EventSongbooksTableTableManager(_db, _db.eventSongbooks);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
  $$FavouritesTableTableManager get favourites =>
      $$FavouritesTableTableManager(_db, _db.favourites);
  $$RecentSongsTableTableManager get recentSongs =>
      $$RecentSongsTableTableManager(_db, _db.recentSongs);
  $$MediaCachesTableTableManager get mediaCaches =>
      $$MediaCachesTableTableManager(_db, _db.mediaCaches);
}
