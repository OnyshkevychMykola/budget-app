// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<String> created = GeneratedColumn<String>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<String> modified = GeneratedColumn<String>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRemovedMeta = const VerificationMeta(
    'isRemoved',
  );
  @override
  late final GeneratedColumn<bool> isRemoved = GeneratedColumn<bool>(
    'is_removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ignoreInBalanceMeta = const VerificationMeta(
    'ignoreInBalance',
  );
  @override
  late final GeneratedColumn<bool> ignoreInBalance = GeneratedColumn<bool>(
    'ignore_in_balance',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ignore_in_balance" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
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
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    created,
    modified,
    isRemoved,
    title,
    icon,
    color,
    currencyCode,
    ignoreInBalance,
    isArchived,
    comment,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('is_removed')) {
      context.handle(
        _isRemovedMeta,
        isRemoved.isAcceptableOrUnknown(data['is_removed']!, _isRemovedMeta),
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
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('ignore_in_balance')) {
      context.handle(
        _ignoreInBalanceMeta,
        ignoreInBalance.isAcceptableOrUnknown(
          data['ignore_in_balance']!,
          _ignoreInBalanceMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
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
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified'],
      )!,
      isRemoved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_removed'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      ignoreInBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ignore_in_balance'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String uid;
  final String created;
  final String modified;
  final bool isRemoved;
  final String title;
  final String icon;
  final int color;
  final String currencyCode;
  final bool ignoreInBalance;
  final bool isArchived;
  final String? comment;
  final int position;
  const Account({
    required this.uid,
    required this.created,
    required this.modified,
    required this.isRemoved,
    required this.title,
    required this.icon,
    required this.color,
    required this.currencyCode,
    required this.ignoreInBalance,
    required this.isArchived,
    this.comment,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['created'] = Variable<String>(created);
    map['modified'] = Variable<String>(modified);
    map['is_removed'] = Variable<bool>(isRemoved);
    map['title'] = Variable<String>(title);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['currency_code'] = Variable<String>(currencyCode);
    map['ignore_in_balance'] = Variable<bool>(ignoreInBalance);
    map['is_archived'] = Variable<bool>(isArchived);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      uid: Value(uid),
      created: Value(created),
      modified: Value(modified),
      isRemoved: Value(isRemoved),
      title: Value(title),
      icon: Value(icon),
      color: Value(color),
      currencyCode: Value(currencyCode),
      ignoreInBalance: Value(ignoreInBalance),
      isArchived: Value(isArchived),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      position: Value(position),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      uid: serializer.fromJson<String>(json['uid']),
      created: serializer.fromJson<String>(json['created']),
      modified: serializer.fromJson<String>(json['modified']),
      isRemoved: serializer.fromJson<bool>(json['isRemoved']),
      title: serializer.fromJson<String>(json['title']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      ignoreInBalance: serializer.fromJson<bool>(json['ignoreInBalance']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      comment: serializer.fromJson<String?>(json['comment']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'created': serializer.toJson<String>(created),
      'modified': serializer.toJson<String>(modified),
      'isRemoved': serializer.toJson<bool>(isRemoved),
      'title': serializer.toJson<String>(title),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'ignoreInBalance': serializer.toJson<bool>(ignoreInBalance),
      'isArchived': serializer.toJson<bool>(isArchived),
      'comment': serializer.toJson<String?>(comment),
      'position': serializer.toJson<int>(position),
    };
  }

  Account copyWith({
    String? uid,
    String? created,
    String? modified,
    bool? isRemoved,
    String? title,
    String? icon,
    int? color,
    String? currencyCode,
    bool? ignoreInBalance,
    bool? isArchived,
    Value<String?> comment = const Value.absent(),
    int? position,
  }) => Account(
    uid: uid ?? this.uid,
    created: created ?? this.created,
    modified: modified ?? this.modified,
    isRemoved: isRemoved ?? this.isRemoved,
    title: title ?? this.title,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    currencyCode: currencyCode ?? this.currencyCode,
    ignoreInBalance: ignoreInBalance ?? this.ignoreInBalance,
    isArchived: isArchived ?? this.isArchived,
    comment: comment.present ? comment.value : this.comment,
    position: position ?? this.position,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      uid: data.uid.present ? data.uid.value : this.uid,
      created: data.created.present ? data.created.value : this.created,
      modified: data.modified.present ? data.modified.value : this.modified,
      isRemoved: data.isRemoved.present ? data.isRemoved.value : this.isRemoved,
      title: data.title.present ? data.title.value : this.title,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      ignoreInBalance: data.ignoreInBalance.present
          ? data.ignoreInBalance.value
          : this.ignoreInBalance,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      comment: data.comment.present ? data.comment.value : this.comment,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('ignoreInBalance: $ignoreInBalance, ')
          ..write('isArchived: $isArchived, ')
          ..write('comment: $comment, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    created,
    modified,
    isRemoved,
    title,
    icon,
    color,
    currencyCode,
    ignoreInBalance,
    isArchived,
    comment,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.uid == this.uid &&
          other.created == this.created &&
          other.modified == this.modified &&
          other.isRemoved == this.isRemoved &&
          other.title == this.title &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.currencyCode == this.currencyCode &&
          other.ignoreInBalance == this.ignoreInBalance &&
          other.isArchived == this.isArchived &&
          other.comment == this.comment &&
          other.position == this.position);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> uid;
  final Value<String> created;
  final Value<String> modified;
  final Value<bool> isRemoved;
  final Value<String> title;
  final Value<String> icon;
  final Value<int> color;
  final Value<String> currencyCode;
  final Value<bool> ignoreInBalance;
  final Value<bool> isArchived;
  final Value<String?> comment;
  final Value<int> position;
  final Value<int> rowid;
  const AccountsCompanion({
    this.uid = const Value.absent(),
    this.created = const Value.absent(),
    this.modified = const Value.absent(),
    this.isRemoved = const Value.absent(),
    this.title = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.ignoreInBalance = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.comment = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String uid,
    required String created,
    required String modified,
    this.isRemoved = const Value.absent(),
    required String title,
    required String icon,
    required int color,
    required String currencyCode,
    this.ignoreInBalance = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.comment = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       created = Value(created),
       modified = Value(modified),
       title = Value(title),
       icon = Value(icon),
       color = Value(color),
       currencyCode = Value(currencyCode);
  static Insertable<Account> custom({
    Expression<String>? uid,
    Expression<String>? created,
    Expression<String>? modified,
    Expression<bool>? isRemoved,
    Expression<String>? title,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<String>? currencyCode,
    Expression<bool>? ignoreInBalance,
    Expression<bool>? isArchived,
    Expression<String>? comment,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (created != null) 'created': created,
      if (modified != null) 'modified': modified,
      if (isRemoved != null) 'is_removed': isRemoved,
      if (title != null) 'title': title,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (ignoreInBalance != null) 'ignore_in_balance': ignoreInBalance,
      if (isArchived != null) 'is_archived': isArchived,
      if (comment != null) 'comment': comment,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? uid,
    Value<String>? created,
    Value<String>? modified,
    Value<bool>? isRemoved,
    Value<String>? title,
    Value<String>? icon,
    Value<int>? color,
    Value<String>? currencyCode,
    Value<bool>? ignoreInBalance,
    Value<bool>? isArchived,
    Value<String?>? comment,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      uid: uid ?? this.uid,
      created: created ?? this.created,
      modified: modified ?? this.modified,
      isRemoved: isRemoved ?? this.isRemoved,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      currencyCode: currencyCode ?? this.currencyCode,
      ignoreInBalance: ignoreInBalance ?? this.ignoreInBalance,
      isArchived: isArchived ?? this.isArchived,
      comment: comment ?? this.comment,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (created.present) {
      map['created'] = Variable<String>(created.value);
    }
    if (modified.present) {
      map['modified'] = Variable<String>(modified.value);
    }
    if (isRemoved.present) {
      map['is_removed'] = Variable<bool>(isRemoved.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (ignoreInBalance.present) {
      map['ignore_in_balance'] = Variable<bool>(ignoreInBalance.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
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
    return (StringBuffer('AccountsCompanion(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('ignoreInBalance: $ignoreInBalance, ')
          ..write('isArchived: $isArchived, ')
          ..write('comment: $comment, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<String> created = GeneratedColumn<String>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<String> modified = GeneratedColumn<String>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRemovedMeta = const VerificationMeta(
    'isRemoved',
  );
  @override
  late final GeneratedColumn<bool> isRemoved = GeneratedColumn<bool>(
    'is_removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitAmountMeta = const VerificationMeta(
    'limitAmount',
  );
  @override
  late final GeneratedColumn<int> limitAmount = GeneratedColumn<int>(
    'limit_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _useCountMeta = const VerificationMeta(
    'useCount',
  );
  @override
  late final GeneratedColumn<int> useCount = GeneratedColumn<int>(
    'use_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUseMeta = const VerificationMeta(
    'lastUse',
  );
  @override
  late final GeneratedColumn<String> lastUse = GeneratedColumn<String>(
    'last_use',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    created,
    modified,
    isRemoved,
    type,
    title,
    icon,
    color,
    limitAmount,
    position,
    useCount,
    lastUse,
    isArchived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('is_removed')) {
      context.handle(
        _isRemovedMeta,
        isRemoved.isAcceptableOrUnknown(data['is_removed']!, _isRemovedMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('limit_amount')) {
      context.handle(
        _limitAmountMeta,
        limitAmount.isAcceptableOrUnknown(
          data['limit_amount']!,
          _limitAmountMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('use_count')) {
      context.handle(
        _useCountMeta,
        useCount.isAcceptableOrUnknown(data['use_count']!, _useCountMeta),
      );
    }
    if (data.containsKey('last_use')) {
      context.handle(
        _lastUseMeta,
        lastUse.isAcceptableOrUnknown(data['last_use']!, _lastUseMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified'],
      )!,
      isRemoved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_removed'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      limitAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_amount'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      useCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}use_count'],
      )!,
      lastUse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_use'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String uid;
  final String created;
  final String modified;
  final bool isRemoved;

  /// `Expense` or `Income`.
  final String type;
  final String title;
  final String icon;
  final int color;
  final int? limitAmount;
  final int position;
  final int useCount;
  final String? lastUse;
  final bool isArchived;
  const Category({
    required this.uid,
    required this.created,
    required this.modified,
    required this.isRemoved,
    required this.type,
    required this.title,
    required this.icon,
    required this.color,
    this.limitAmount,
    required this.position,
    required this.useCount,
    this.lastUse,
    required this.isArchived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['created'] = Variable<String>(created);
    map['modified'] = Variable<String>(modified);
    map['is_removed'] = Variable<bool>(isRemoved);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    if (!nullToAbsent || limitAmount != null) {
      map['limit_amount'] = Variable<int>(limitAmount);
    }
    map['position'] = Variable<int>(position);
    map['use_count'] = Variable<int>(useCount);
    if (!nullToAbsent || lastUse != null) {
      map['last_use'] = Variable<String>(lastUse);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      uid: Value(uid),
      created: Value(created),
      modified: Value(modified),
      isRemoved: Value(isRemoved),
      type: Value(type),
      title: Value(title),
      icon: Value(icon),
      color: Value(color),
      limitAmount: limitAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(limitAmount),
      position: Value(position),
      useCount: Value(useCount),
      lastUse: lastUse == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUse),
      isArchived: Value(isArchived),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      uid: serializer.fromJson<String>(json['uid']),
      created: serializer.fromJson<String>(json['created']),
      modified: serializer.fromJson<String>(json['modified']),
      isRemoved: serializer.fromJson<bool>(json['isRemoved']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      limitAmount: serializer.fromJson<int?>(json['limitAmount']),
      position: serializer.fromJson<int>(json['position']),
      useCount: serializer.fromJson<int>(json['useCount']),
      lastUse: serializer.fromJson<String?>(json['lastUse']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'created': serializer.toJson<String>(created),
      'modified': serializer.toJson<String>(modified),
      'isRemoved': serializer.toJson<bool>(isRemoved),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'limitAmount': serializer.toJson<int?>(limitAmount),
      'position': serializer.toJson<int>(position),
      'useCount': serializer.toJson<int>(useCount),
      'lastUse': serializer.toJson<String?>(lastUse),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  Category copyWith({
    String? uid,
    String? created,
    String? modified,
    bool? isRemoved,
    String? type,
    String? title,
    String? icon,
    int? color,
    Value<int?> limitAmount = const Value.absent(),
    int? position,
    int? useCount,
    Value<String?> lastUse = const Value.absent(),
    bool? isArchived,
  }) => Category(
    uid: uid ?? this.uid,
    created: created ?? this.created,
    modified: modified ?? this.modified,
    isRemoved: isRemoved ?? this.isRemoved,
    type: type ?? this.type,
    title: title ?? this.title,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    limitAmount: limitAmount.present ? limitAmount.value : this.limitAmount,
    position: position ?? this.position,
    useCount: useCount ?? this.useCount,
    lastUse: lastUse.present ? lastUse.value : this.lastUse,
    isArchived: isArchived ?? this.isArchived,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      uid: data.uid.present ? data.uid.value : this.uid,
      created: data.created.present ? data.created.value : this.created,
      modified: data.modified.present ? data.modified.value : this.modified,
      isRemoved: data.isRemoved.present ? data.isRemoved.value : this.isRemoved,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      limitAmount: data.limitAmount.present
          ? data.limitAmount.value
          : this.limitAmount,
      position: data.position.present ? data.position.value : this.position,
      useCount: data.useCount.present ? data.useCount.value : this.useCount,
      lastUse: data.lastUse.present ? data.lastUse.value : this.lastUse,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('limitAmount: $limitAmount, ')
          ..write('position: $position, ')
          ..write('useCount: $useCount, ')
          ..write('lastUse: $lastUse, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    created,
    modified,
    isRemoved,
    type,
    title,
    icon,
    color,
    limitAmount,
    position,
    useCount,
    lastUse,
    isArchived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.uid == this.uid &&
          other.created == this.created &&
          other.modified == this.modified &&
          other.isRemoved == this.isRemoved &&
          other.type == this.type &&
          other.title == this.title &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.limitAmount == this.limitAmount &&
          other.position == this.position &&
          other.useCount == this.useCount &&
          other.lastUse == this.lastUse &&
          other.isArchived == this.isArchived);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> uid;
  final Value<String> created;
  final Value<String> modified;
  final Value<bool> isRemoved;
  final Value<String> type;
  final Value<String> title;
  final Value<String> icon;
  final Value<int> color;
  final Value<int?> limitAmount;
  final Value<int> position;
  final Value<int> useCount;
  final Value<String?> lastUse;
  final Value<bool> isArchived;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.uid = const Value.absent(),
    this.created = const Value.absent(),
    this.modified = const Value.absent(),
    this.isRemoved = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.limitAmount = const Value.absent(),
    this.position = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUse = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String uid,
    required String created,
    required String modified,
    this.isRemoved = const Value.absent(),
    required String type,
    required String title,
    required String icon,
    required int color,
    this.limitAmount = const Value.absent(),
    this.position = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUse = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       created = Value(created),
       modified = Value(modified),
       type = Value(type),
       title = Value(title),
       icon = Value(icon),
       color = Value(color);
  static Insertable<Category> custom({
    Expression<String>? uid,
    Expression<String>? created,
    Expression<String>? modified,
    Expression<bool>? isRemoved,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<int>? limitAmount,
    Expression<int>? position,
    Expression<int>? useCount,
    Expression<String>? lastUse,
    Expression<bool>? isArchived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (created != null) 'created': created,
      if (modified != null) 'modified': modified,
      if (isRemoved != null) 'is_removed': isRemoved,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (limitAmount != null) 'limit_amount': limitAmount,
      if (position != null) 'position': position,
      if (useCount != null) 'use_count': useCount,
      if (lastUse != null) 'last_use': lastUse,
      if (isArchived != null) 'is_archived': isArchived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? uid,
    Value<String>? created,
    Value<String>? modified,
    Value<bool>? isRemoved,
    Value<String>? type,
    Value<String>? title,
    Value<String>? icon,
    Value<int>? color,
    Value<int?>? limitAmount,
    Value<int>? position,
    Value<int>? useCount,
    Value<String?>? lastUse,
    Value<bool>? isArchived,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      uid: uid ?? this.uid,
      created: created ?? this.created,
      modified: modified ?? this.modified,
      isRemoved: isRemoved ?? this.isRemoved,
      type: type ?? this.type,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      limitAmount: limitAmount ?? this.limitAmount,
      position: position ?? this.position,
      useCount: useCount ?? this.useCount,
      lastUse: lastUse ?? this.lastUse,
      isArchived: isArchived ?? this.isArchived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (created.present) {
      map['created'] = Variable<String>(created.value);
    }
    if (modified.present) {
      map['modified'] = Variable<String>(modified.value);
    }
    if (isRemoved.present) {
      map['is_removed'] = Variable<bool>(isRemoved.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (limitAmount.present) {
      map['limit_amount'] = Variable<int>(limitAmount.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (useCount.present) {
      map['use_count'] = Variable<int>(useCount.value);
    }
    if (lastUse.present) {
      map['last_use'] = Variable<String>(lastUse.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('limitAmount: $limitAmount, ')
          ..write('position: $position, ')
          ..write('useCount: $useCount, ')
          ..write('lastUse: $lastUse, ')
          ..write('isArchived: $isArchived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TxnsTable extends Txns with TableInfo<$TxnsTable, Txn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TxnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<String> created = GeneratedColumn<String>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<String> modified = GeneratedColumn<String>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRemovedMeta = const VerificationMeta(
    'isRemoved',
  );
  @override
  late final GeneratedColumn<bool> isRemoved = GeneratedColumn<bool>(
    'is_removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountUidMeta = const VerificationMeta(
    'accountUid',
  );
  @override
  late final GeneratedColumn<String> accountUid = GeneratedColumn<String>(
    'account_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryUidMeta = const VerificationMeta(
    'categoryUid',
  );
  @override
  late final GeneratedColumn<String> categoryUid = GeneratedColumn<String>(
    'category_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountInAccountCurrencyMeta =
      const VerificationMeta('amountInAccountCurrency');
  @override
  late final GeneratedColumn<int> amountInAccountCurrency =
      GeneratedColumn<int>(
        'amount_in_account_currency',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _accountCurrencyCodeMeta =
      const VerificationMeta('accountCurrencyCode');
  @override
  late final GeneratedColumn<String> accountCurrencyCode =
      GeneratedColumn<String>(
        'account_currency_code',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _amountInRealCurrencyMeta =
      const VerificationMeta('amountInRealCurrency');
  @override
  late final GeneratedColumn<int> amountInRealCurrency = GeneratedColumn<int>(
    'amount_in_real_currency',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realCurrencyCodeMeta = const VerificationMeta(
    'realCurrencyCode',
  );
  @override
  late final GeneratedColumn<String> realCurrencyCode = GeneratedColumn<String>(
    'real_currency_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountInDefaultCurrencyMeta =
      const VerificationMeta('amountInDefaultCurrency');
  @override
  late final GeneratedColumn<int> amountInDefaultCurrency =
      GeneratedColumn<int>(
        'amount_in_default_currency',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    created,
    modified,
    isRemoved,
    type,
    accountUid,
    categoryUid,
    date,
    amountInAccountCurrency,
    accountCurrencyCode,
    amountInRealCurrency,
    realCurrencyCode,
    amountInDefaultCurrency,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'txns';
  @override
  VerificationContext validateIntegrity(
    Insertable<Txn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('is_removed')) {
      context.handle(
        _isRemovedMeta,
        isRemoved.isAcceptableOrUnknown(data['is_removed']!, _isRemovedMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('account_uid')) {
      context.handle(
        _accountUidMeta,
        accountUid.isAcceptableOrUnknown(data['account_uid']!, _accountUidMeta),
      );
    } else if (isInserting) {
      context.missing(_accountUidMeta);
    }
    if (data.containsKey('category_uid')) {
      context.handle(
        _categoryUidMeta,
        categoryUid.isAcceptableOrUnknown(
          data['category_uid']!,
          _categoryUidMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount_in_account_currency')) {
      context.handle(
        _amountInAccountCurrencyMeta,
        amountInAccountCurrency.isAcceptableOrUnknown(
          data['amount_in_account_currency']!,
          _amountInAccountCurrencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountInAccountCurrencyMeta);
    }
    if (data.containsKey('account_currency_code')) {
      context.handle(
        _accountCurrencyCodeMeta,
        accountCurrencyCode.isAcceptableOrUnknown(
          data['account_currency_code']!,
          _accountCurrencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountCurrencyCodeMeta);
    }
    if (data.containsKey('amount_in_real_currency')) {
      context.handle(
        _amountInRealCurrencyMeta,
        amountInRealCurrency.isAcceptableOrUnknown(
          data['amount_in_real_currency']!,
          _amountInRealCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('real_currency_code')) {
      context.handle(
        _realCurrencyCodeMeta,
        realCurrencyCode.isAcceptableOrUnknown(
          data['real_currency_code']!,
          _realCurrencyCodeMeta,
        ),
      );
    }
    if (data.containsKey('amount_in_default_currency')) {
      context.handle(
        _amountInDefaultCurrencyMeta,
        amountInDefaultCurrency.isAcceptableOrUnknown(
          data['amount_in_default_currency']!,
          _amountInDefaultCurrencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountInDefaultCurrencyMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  Txn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Txn(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified'],
      )!,
      isRemoved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_removed'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      accountUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_uid'],
      )!,
      categoryUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_uid'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      amountInAccountCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_in_account_currency'],
      )!,
      accountCurrencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_currency_code'],
      )!,
      amountInRealCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_in_real_currency'],
      ),
      realCurrencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}real_currency_code'],
      ),
      amountInDefaultCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_in_default_currency'],
      )!,
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      )!,
    );
  }

  @override
  $TxnsTable createAlias(String alias) {
    return $TxnsTable(attachedDatabase, alias);
  }
}

class Txn extends DataClass implements Insertable<Txn> {
  final String uid;
  final String created;
  final String modified;
  final bool isRemoved;

  /// `Expense` or `Income`.
  final String type;
  final String accountUid;
  final String? categoryUid;

  /// Local calendar date `YYYY-MM-DD`.
  final String date;
  final int amountInAccountCurrency;
  final String accountCurrencyCode;
  final int? amountInRealCurrency;
  final String? realCurrencyCode;
  final int amountInDefaultCurrency;
  final String comment;
  const Txn({
    required this.uid,
    required this.created,
    required this.modified,
    required this.isRemoved,
    required this.type,
    required this.accountUid,
    this.categoryUid,
    required this.date,
    required this.amountInAccountCurrency,
    required this.accountCurrencyCode,
    this.amountInRealCurrency,
    this.realCurrencyCode,
    required this.amountInDefaultCurrency,
    required this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['created'] = Variable<String>(created);
    map['modified'] = Variable<String>(modified);
    map['is_removed'] = Variable<bool>(isRemoved);
    map['type'] = Variable<String>(type);
    map['account_uid'] = Variable<String>(accountUid);
    if (!nullToAbsent || categoryUid != null) {
      map['category_uid'] = Variable<String>(categoryUid);
    }
    map['date'] = Variable<String>(date);
    map['amount_in_account_currency'] = Variable<int>(amountInAccountCurrency);
    map['account_currency_code'] = Variable<String>(accountCurrencyCode);
    if (!nullToAbsent || amountInRealCurrency != null) {
      map['amount_in_real_currency'] = Variable<int>(amountInRealCurrency);
    }
    if (!nullToAbsent || realCurrencyCode != null) {
      map['real_currency_code'] = Variable<String>(realCurrencyCode);
    }
    map['amount_in_default_currency'] = Variable<int>(amountInDefaultCurrency);
    map['comment'] = Variable<String>(comment);
    return map;
  }

  TxnsCompanion toCompanion(bool nullToAbsent) {
    return TxnsCompanion(
      uid: Value(uid),
      created: Value(created),
      modified: Value(modified),
      isRemoved: Value(isRemoved),
      type: Value(type),
      accountUid: Value(accountUid),
      categoryUid: categoryUid == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryUid),
      date: Value(date),
      amountInAccountCurrency: Value(amountInAccountCurrency),
      accountCurrencyCode: Value(accountCurrencyCode),
      amountInRealCurrency: amountInRealCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(amountInRealCurrency),
      realCurrencyCode: realCurrencyCode == null && nullToAbsent
          ? const Value.absent()
          : Value(realCurrencyCode),
      amountInDefaultCurrency: Value(amountInDefaultCurrency),
      comment: Value(comment),
    );
  }

  factory Txn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Txn(
      uid: serializer.fromJson<String>(json['uid']),
      created: serializer.fromJson<String>(json['created']),
      modified: serializer.fromJson<String>(json['modified']),
      isRemoved: serializer.fromJson<bool>(json['isRemoved']),
      type: serializer.fromJson<String>(json['type']),
      accountUid: serializer.fromJson<String>(json['accountUid']),
      categoryUid: serializer.fromJson<String?>(json['categoryUid']),
      date: serializer.fromJson<String>(json['date']),
      amountInAccountCurrency: serializer.fromJson<int>(
        json['amountInAccountCurrency'],
      ),
      accountCurrencyCode: serializer.fromJson<String>(
        json['accountCurrencyCode'],
      ),
      amountInRealCurrency: serializer.fromJson<int?>(
        json['amountInRealCurrency'],
      ),
      realCurrencyCode: serializer.fromJson<String?>(json['realCurrencyCode']),
      amountInDefaultCurrency: serializer.fromJson<int>(
        json['amountInDefaultCurrency'],
      ),
      comment: serializer.fromJson<String>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'created': serializer.toJson<String>(created),
      'modified': serializer.toJson<String>(modified),
      'isRemoved': serializer.toJson<bool>(isRemoved),
      'type': serializer.toJson<String>(type),
      'accountUid': serializer.toJson<String>(accountUid),
      'categoryUid': serializer.toJson<String?>(categoryUid),
      'date': serializer.toJson<String>(date),
      'amountInAccountCurrency': serializer.toJson<int>(
        amountInAccountCurrency,
      ),
      'accountCurrencyCode': serializer.toJson<String>(accountCurrencyCode),
      'amountInRealCurrency': serializer.toJson<int?>(amountInRealCurrency),
      'realCurrencyCode': serializer.toJson<String?>(realCurrencyCode),
      'amountInDefaultCurrency': serializer.toJson<int>(
        amountInDefaultCurrency,
      ),
      'comment': serializer.toJson<String>(comment),
    };
  }

  Txn copyWith({
    String? uid,
    String? created,
    String? modified,
    bool? isRemoved,
    String? type,
    String? accountUid,
    Value<String?> categoryUid = const Value.absent(),
    String? date,
    int? amountInAccountCurrency,
    String? accountCurrencyCode,
    Value<int?> amountInRealCurrency = const Value.absent(),
    Value<String?> realCurrencyCode = const Value.absent(),
    int? amountInDefaultCurrency,
    String? comment,
  }) => Txn(
    uid: uid ?? this.uid,
    created: created ?? this.created,
    modified: modified ?? this.modified,
    isRemoved: isRemoved ?? this.isRemoved,
    type: type ?? this.type,
    accountUid: accountUid ?? this.accountUid,
    categoryUid: categoryUid.present ? categoryUid.value : this.categoryUid,
    date: date ?? this.date,
    amountInAccountCurrency:
        amountInAccountCurrency ?? this.amountInAccountCurrency,
    accountCurrencyCode: accountCurrencyCode ?? this.accountCurrencyCode,
    amountInRealCurrency: amountInRealCurrency.present
        ? amountInRealCurrency.value
        : this.amountInRealCurrency,
    realCurrencyCode: realCurrencyCode.present
        ? realCurrencyCode.value
        : this.realCurrencyCode,
    amountInDefaultCurrency:
        amountInDefaultCurrency ?? this.amountInDefaultCurrency,
    comment: comment ?? this.comment,
  );
  Txn copyWithCompanion(TxnsCompanion data) {
    return Txn(
      uid: data.uid.present ? data.uid.value : this.uid,
      created: data.created.present ? data.created.value : this.created,
      modified: data.modified.present ? data.modified.value : this.modified,
      isRemoved: data.isRemoved.present ? data.isRemoved.value : this.isRemoved,
      type: data.type.present ? data.type.value : this.type,
      accountUid: data.accountUid.present
          ? data.accountUid.value
          : this.accountUid,
      categoryUid: data.categoryUid.present
          ? data.categoryUid.value
          : this.categoryUid,
      date: data.date.present ? data.date.value : this.date,
      amountInAccountCurrency: data.amountInAccountCurrency.present
          ? data.amountInAccountCurrency.value
          : this.amountInAccountCurrency,
      accountCurrencyCode: data.accountCurrencyCode.present
          ? data.accountCurrencyCode.value
          : this.accountCurrencyCode,
      amountInRealCurrency: data.amountInRealCurrency.present
          ? data.amountInRealCurrency.value
          : this.amountInRealCurrency,
      realCurrencyCode: data.realCurrencyCode.present
          ? data.realCurrencyCode.value
          : this.realCurrencyCode,
      amountInDefaultCurrency: data.amountInDefaultCurrency.present
          ? data.amountInDefaultCurrency.value
          : this.amountInDefaultCurrency,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Txn(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('type: $type, ')
          ..write('accountUid: $accountUid, ')
          ..write('categoryUid: $categoryUid, ')
          ..write('date: $date, ')
          ..write('amountInAccountCurrency: $amountInAccountCurrency, ')
          ..write('accountCurrencyCode: $accountCurrencyCode, ')
          ..write('amountInRealCurrency: $amountInRealCurrency, ')
          ..write('realCurrencyCode: $realCurrencyCode, ')
          ..write('amountInDefaultCurrency: $amountInDefaultCurrency, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    created,
    modified,
    isRemoved,
    type,
    accountUid,
    categoryUid,
    date,
    amountInAccountCurrency,
    accountCurrencyCode,
    amountInRealCurrency,
    realCurrencyCode,
    amountInDefaultCurrency,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Txn &&
          other.uid == this.uid &&
          other.created == this.created &&
          other.modified == this.modified &&
          other.isRemoved == this.isRemoved &&
          other.type == this.type &&
          other.accountUid == this.accountUid &&
          other.categoryUid == this.categoryUid &&
          other.date == this.date &&
          other.amountInAccountCurrency == this.amountInAccountCurrency &&
          other.accountCurrencyCode == this.accountCurrencyCode &&
          other.amountInRealCurrency == this.amountInRealCurrency &&
          other.realCurrencyCode == this.realCurrencyCode &&
          other.amountInDefaultCurrency == this.amountInDefaultCurrency &&
          other.comment == this.comment);
}

class TxnsCompanion extends UpdateCompanion<Txn> {
  final Value<String> uid;
  final Value<String> created;
  final Value<String> modified;
  final Value<bool> isRemoved;
  final Value<String> type;
  final Value<String> accountUid;
  final Value<String?> categoryUid;
  final Value<String> date;
  final Value<int> amountInAccountCurrency;
  final Value<String> accountCurrencyCode;
  final Value<int?> amountInRealCurrency;
  final Value<String?> realCurrencyCode;
  final Value<int> amountInDefaultCurrency;
  final Value<String> comment;
  final Value<int> rowid;
  const TxnsCompanion({
    this.uid = const Value.absent(),
    this.created = const Value.absent(),
    this.modified = const Value.absent(),
    this.isRemoved = const Value.absent(),
    this.type = const Value.absent(),
    this.accountUid = const Value.absent(),
    this.categoryUid = const Value.absent(),
    this.date = const Value.absent(),
    this.amountInAccountCurrency = const Value.absent(),
    this.accountCurrencyCode = const Value.absent(),
    this.amountInRealCurrency = const Value.absent(),
    this.realCurrencyCode = const Value.absent(),
    this.amountInDefaultCurrency = const Value.absent(),
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TxnsCompanion.insert({
    required String uid,
    required String created,
    required String modified,
    this.isRemoved = const Value.absent(),
    required String type,
    required String accountUid,
    this.categoryUid = const Value.absent(),
    required String date,
    required int amountInAccountCurrency,
    required String accountCurrencyCode,
    this.amountInRealCurrency = const Value.absent(),
    this.realCurrencyCode = const Value.absent(),
    required int amountInDefaultCurrency,
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       created = Value(created),
       modified = Value(modified),
       type = Value(type),
       accountUid = Value(accountUid),
       date = Value(date),
       amountInAccountCurrency = Value(amountInAccountCurrency),
       accountCurrencyCode = Value(accountCurrencyCode),
       amountInDefaultCurrency = Value(amountInDefaultCurrency);
  static Insertable<Txn> custom({
    Expression<String>? uid,
    Expression<String>? created,
    Expression<String>? modified,
    Expression<bool>? isRemoved,
    Expression<String>? type,
    Expression<String>? accountUid,
    Expression<String>? categoryUid,
    Expression<String>? date,
    Expression<int>? amountInAccountCurrency,
    Expression<String>? accountCurrencyCode,
    Expression<int>? amountInRealCurrency,
    Expression<String>? realCurrencyCode,
    Expression<int>? amountInDefaultCurrency,
    Expression<String>? comment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (created != null) 'created': created,
      if (modified != null) 'modified': modified,
      if (isRemoved != null) 'is_removed': isRemoved,
      if (type != null) 'type': type,
      if (accountUid != null) 'account_uid': accountUid,
      if (categoryUid != null) 'category_uid': categoryUid,
      if (date != null) 'date': date,
      if (amountInAccountCurrency != null)
        'amount_in_account_currency': amountInAccountCurrency,
      if (accountCurrencyCode != null)
        'account_currency_code': accountCurrencyCode,
      if (amountInRealCurrency != null)
        'amount_in_real_currency': amountInRealCurrency,
      if (realCurrencyCode != null) 'real_currency_code': realCurrencyCode,
      if (amountInDefaultCurrency != null)
        'amount_in_default_currency': amountInDefaultCurrency,
      if (comment != null) 'comment': comment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TxnsCompanion copyWith({
    Value<String>? uid,
    Value<String>? created,
    Value<String>? modified,
    Value<bool>? isRemoved,
    Value<String>? type,
    Value<String>? accountUid,
    Value<String?>? categoryUid,
    Value<String>? date,
    Value<int>? amountInAccountCurrency,
    Value<String>? accountCurrencyCode,
    Value<int?>? amountInRealCurrency,
    Value<String?>? realCurrencyCode,
    Value<int>? amountInDefaultCurrency,
    Value<String>? comment,
    Value<int>? rowid,
  }) {
    return TxnsCompanion(
      uid: uid ?? this.uid,
      created: created ?? this.created,
      modified: modified ?? this.modified,
      isRemoved: isRemoved ?? this.isRemoved,
      type: type ?? this.type,
      accountUid: accountUid ?? this.accountUid,
      categoryUid: categoryUid ?? this.categoryUid,
      date: date ?? this.date,
      amountInAccountCurrency:
          amountInAccountCurrency ?? this.amountInAccountCurrency,
      accountCurrencyCode: accountCurrencyCode ?? this.accountCurrencyCode,
      amountInRealCurrency: amountInRealCurrency ?? this.amountInRealCurrency,
      realCurrencyCode: realCurrencyCode ?? this.realCurrencyCode,
      amountInDefaultCurrency:
          amountInDefaultCurrency ?? this.amountInDefaultCurrency,
      comment: comment ?? this.comment,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (created.present) {
      map['created'] = Variable<String>(created.value);
    }
    if (modified.present) {
      map['modified'] = Variable<String>(modified.value);
    }
    if (isRemoved.present) {
      map['is_removed'] = Variable<bool>(isRemoved.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (accountUid.present) {
      map['account_uid'] = Variable<String>(accountUid.value);
    }
    if (categoryUid.present) {
      map['category_uid'] = Variable<String>(categoryUid.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (amountInAccountCurrency.present) {
      map['amount_in_account_currency'] = Variable<int>(
        amountInAccountCurrency.value,
      );
    }
    if (accountCurrencyCode.present) {
      map['account_currency_code'] = Variable<String>(
        accountCurrencyCode.value,
      );
    }
    if (amountInRealCurrency.present) {
      map['amount_in_real_currency'] = Variable<int>(
        amountInRealCurrency.value,
      );
    }
    if (realCurrencyCode.present) {
      map['real_currency_code'] = Variable<String>(realCurrencyCode.value);
    }
    if (amountInDefaultCurrency.present) {
      map['amount_in_default_currency'] = Variable<int>(
        amountInDefaultCurrency.value,
      );
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TxnsCompanion(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('type: $type, ')
          ..write('accountUid: $accountUid, ')
          ..write('categoryUid: $categoryUid, ')
          ..write('date: $date, ')
          ..write('amountInAccountCurrency: $amountInAccountCurrency, ')
          ..write('accountCurrencyCode: $accountCurrencyCode, ')
          ..write('amountInRealCurrency: $amountInRealCurrency, ')
          ..write('realCurrencyCode: $realCurrencyCode, ')
          ..write('amountInDefaultCurrency: $amountInDefaultCurrency, ')
          ..write('comment: $comment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransfersTable extends Transfers
    with TableInfo<$TransfersTable, Transfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<String> created = GeneratedColumn<String>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<String> modified = GeneratedColumn<String>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRemovedMeta = const VerificationMeta(
    'isRemoved',
  );
  @override
  late final GeneratedColumn<bool> isRemoved = GeneratedColumn<bool>(
    'is_removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fromAccountUidMeta = const VerificationMeta(
    'fromAccountUid',
  );
  @override
  late final GeneratedColumn<String> fromAccountUid = GeneratedColumn<String>(
    'from_account_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toAccountUidMeta = const VerificationMeta(
    'toAccountUid',
  );
  @override
  late final GeneratedColumn<String> toAccountUid = GeneratedColumn<String>(
    'to_account_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromAmountMeta = const VerificationMeta(
    'fromAmount',
  );
  @override
  late final GeneratedColumn<int> fromAmount = GeneratedColumn<int>(
    'from_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromCurrencyCodeMeta = const VerificationMeta(
    'fromCurrencyCode',
  );
  @override
  late final GeneratedColumn<String> fromCurrencyCode = GeneratedColumn<String>(
    'from_currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toAmountMeta = const VerificationMeta(
    'toAmount',
  );
  @override
  late final GeneratedColumn<int> toAmount = GeneratedColumn<int>(
    'to_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toCurrencyCodeMeta = const VerificationMeta(
    'toCurrencyCode',
  );
  @override
  late final GeneratedColumn<String> toCurrencyCode = GeneratedColumn<String>(
    'to_currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    created,
    modified,
    isRemoved,
    fromAccountUid,
    toAccountUid,
    fromAmount,
    fromCurrencyCode,
    toAmount,
    toCurrencyCode,
    date,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transfer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('is_removed')) {
      context.handle(
        _isRemovedMeta,
        isRemoved.isAcceptableOrUnknown(data['is_removed']!, _isRemovedMeta),
      );
    }
    if (data.containsKey('from_account_uid')) {
      context.handle(
        _fromAccountUidMeta,
        fromAccountUid.isAcceptableOrUnknown(
          data['from_account_uid']!,
          _fromAccountUidMeta,
        ),
      );
    }
    if (data.containsKey('to_account_uid')) {
      context.handle(
        _toAccountUidMeta,
        toAccountUid.isAcceptableOrUnknown(
          data['to_account_uid']!,
          _toAccountUidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toAccountUidMeta);
    }
    if (data.containsKey('from_amount')) {
      context.handle(
        _fromAmountMeta,
        fromAmount.isAcceptableOrUnknown(data['from_amount']!, _fromAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_fromAmountMeta);
    }
    if (data.containsKey('from_currency_code')) {
      context.handle(
        _fromCurrencyCodeMeta,
        fromCurrencyCode.isAcceptableOrUnknown(
          data['from_currency_code']!,
          _fromCurrencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromCurrencyCodeMeta);
    }
    if (data.containsKey('to_amount')) {
      context.handle(
        _toAmountMeta,
        toAmount.isAcceptableOrUnknown(data['to_amount']!, _toAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_toAmountMeta);
    }
    if (data.containsKey('to_currency_code')) {
      context.handle(
        _toCurrencyCodeMeta,
        toCurrencyCode.isAcceptableOrUnknown(
          data['to_currency_code']!,
          _toCurrencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toCurrencyCodeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  Transfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transfer(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified'],
      )!,
      isRemoved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_removed'],
      )!,
      fromAccountUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_account_uid'],
      ),
      toAccountUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_account_uid'],
      )!,
      fromAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_amount'],
      )!,
      fromCurrencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_currency_code'],
      )!,
      toAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_amount'],
      )!,
      toCurrencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_currency_code'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      )!,
    );
  }

  @override
  $TransfersTable createAlias(String alias) {
    return $TransfersTable(attachedDatabase, alias);
  }
}

class Transfer extends DataClass implements Insertable<Transfer> {
  final String uid;
  final String created;
  final String modified;
  final bool isRemoved;

  /// Null means an opening balance of [toAccountUid].
  final String? fromAccountUid;
  final String toAccountUid;
  final int fromAmount;
  final String fromCurrencyCode;
  final int toAmount;
  final String toCurrencyCode;
  final String date;
  final String comment;
  const Transfer({
    required this.uid,
    required this.created,
    required this.modified,
    required this.isRemoved,
    this.fromAccountUid,
    required this.toAccountUid,
    required this.fromAmount,
    required this.fromCurrencyCode,
    required this.toAmount,
    required this.toCurrencyCode,
    required this.date,
    required this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['created'] = Variable<String>(created);
    map['modified'] = Variable<String>(modified);
    map['is_removed'] = Variable<bool>(isRemoved);
    if (!nullToAbsent || fromAccountUid != null) {
      map['from_account_uid'] = Variable<String>(fromAccountUid);
    }
    map['to_account_uid'] = Variable<String>(toAccountUid);
    map['from_amount'] = Variable<int>(fromAmount);
    map['from_currency_code'] = Variable<String>(fromCurrencyCode);
    map['to_amount'] = Variable<int>(toAmount);
    map['to_currency_code'] = Variable<String>(toCurrencyCode);
    map['date'] = Variable<String>(date);
    map['comment'] = Variable<String>(comment);
    return map;
  }

  TransfersCompanion toCompanion(bool nullToAbsent) {
    return TransfersCompanion(
      uid: Value(uid),
      created: Value(created),
      modified: Value(modified),
      isRemoved: Value(isRemoved),
      fromAccountUid: fromAccountUid == null && nullToAbsent
          ? const Value.absent()
          : Value(fromAccountUid),
      toAccountUid: Value(toAccountUid),
      fromAmount: Value(fromAmount),
      fromCurrencyCode: Value(fromCurrencyCode),
      toAmount: Value(toAmount),
      toCurrencyCode: Value(toCurrencyCode),
      date: Value(date),
      comment: Value(comment),
    );
  }

  factory Transfer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transfer(
      uid: serializer.fromJson<String>(json['uid']),
      created: serializer.fromJson<String>(json['created']),
      modified: serializer.fromJson<String>(json['modified']),
      isRemoved: serializer.fromJson<bool>(json['isRemoved']),
      fromAccountUid: serializer.fromJson<String?>(json['fromAccountUid']),
      toAccountUid: serializer.fromJson<String>(json['toAccountUid']),
      fromAmount: serializer.fromJson<int>(json['fromAmount']),
      fromCurrencyCode: serializer.fromJson<String>(json['fromCurrencyCode']),
      toAmount: serializer.fromJson<int>(json['toAmount']),
      toCurrencyCode: serializer.fromJson<String>(json['toCurrencyCode']),
      date: serializer.fromJson<String>(json['date']),
      comment: serializer.fromJson<String>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'created': serializer.toJson<String>(created),
      'modified': serializer.toJson<String>(modified),
      'isRemoved': serializer.toJson<bool>(isRemoved),
      'fromAccountUid': serializer.toJson<String?>(fromAccountUid),
      'toAccountUid': serializer.toJson<String>(toAccountUid),
      'fromAmount': serializer.toJson<int>(fromAmount),
      'fromCurrencyCode': serializer.toJson<String>(fromCurrencyCode),
      'toAmount': serializer.toJson<int>(toAmount),
      'toCurrencyCode': serializer.toJson<String>(toCurrencyCode),
      'date': serializer.toJson<String>(date),
      'comment': serializer.toJson<String>(comment),
    };
  }

  Transfer copyWith({
    String? uid,
    String? created,
    String? modified,
    bool? isRemoved,
    Value<String?> fromAccountUid = const Value.absent(),
    String? toAccountUid,
    int? fromAmount,
    String? fromCurrencyCode,
    int? toAmount,
    String? toCurrencyCode,
    String? date,
    String? comment,
  }) => Transfer(
    uid: uid ?? this.uid,
    created: created ?? this.created,
    modified: modified ?? this.modified,
    isRemoved: isRemoved ?? this.isRemoved,
    fromAccountUid: fromAccountUid.present
        ? fromAccountUid.value
        : this.fromAccountUid,
    toAccountUid: toAccountUid ?? this.toAccountUid,
    fromAmount: fromAmount ?? this.fromAmount,
    fromCurrencyCode: fromCurrencyCode ?? this.fromCurrencyCode,
    toAmount: toAmount ?? this.toAmount,
    toCurrencyCode: toCurrencyCode ?? this.toCurrencyCode,
    date: date ?? this.date,
    comment: comment ?? this.comment,
  );
  Transfer copyWithCompanion(TransfersCompanion data) {
    return Transfer(
      uid: data.uid.present ? data.uid.value : this.uid,
      created: data.created.present ? data.created.value : this.created,
      modified: data.modified.present ? data.modified.value : this.modified,
      isRemoved: data.isRemoved.present ? data.isRemoved.value : this.isRemoved,
      fromAccountUid: data.fromAccountUid.present
          ? data.fromAccountUid.value
          : this.fromAccountUid,
      toAccountUid: data.toAccountUid.present
          ? data.toAccountUid.value
          : this.toAccountUid,
      fromAmount: data.fromAmount.present
          ? data.fromAmount.value
          : this.fromAmount,
      fromCurrencyCode: data.fromCurrencyCode.present
          ? data.fromCurrencyCode.value
          : this.fromCurrencyCode,
      toAmount: data.toAmount.present ? data.toAmount.value : this.toAmount,
      toCurrencyCode: data.toCurrencyCode.present
          ? data.toCurrencyCode.value
          : this.toCurrencyCode,
      date: data.date.present ? data.date.value : this.date,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transfer(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('fromAccountUid: $fromAccountUid, ')
          ..write('toAccountUid: $toAccountUid, ')
          ..write('fromAmount: $fromAmount, ')
          ..write('fromCurrencyCode: $fromCurrencyCode, ')
          ..write('toAmount: $toAmount, ')
          ..write('toCurrencyCode: $toCurrencyCode, ')
          ..write('date: $date, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    created,
    modified,
    isRemoved,
    fromAccountUid,
    toAccountUid,
    fromAmount,
    fromCurrencyCode,
    toAmount,
    toCurrencyCode,
    date,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transfer &&
          other.uid == this.uid &&
          other.created == this.created &&
          other.modified == this.modified &&
          other.isRemoved == this.isRemoved &&
          other.fromAccountUid == this.fromAccountUid &&
          other.toAccountUid == this.toAccountUid &&
          other.fromAmount == this.fromAmount &&
          other.fromCurrencyCode == this.fromCurrencyCode &&
          other.toAmount == this.toAmount &&
          other.toCurrencyCode == this.toCurrencyCode &&
          other.date == this.date &&
          other.comment == this.comment);
}

class TransfersCompanion extends UpdateCompanion<Transfer> {
  final Value<String> uid;
  final Value<String> created;
  final Value<String> modified;
  final Value<bool> isRemoved;
  final Value<String?> fromAccountUid;
  final Value<String> toAccountUid;
  final Value<int> fromAmount;
  final Value<String> fromCurrencyCode;
  final Value<int> toAmount;
  final Value<String> toCurrencyCode;
  final Value<String> date;
  final Value<String> comment;
  final Value<int> rowid;
  const TransfersCompanion({
    this.uid = const Value.absent(),
    this.created = const Value.absent(),
    this.modified = const Value.absent(),
    this.isRemoved = const Value.absent(),
    this.fromAccountUid = const Value.absent(),
    this.toAccountUid = const Value.absent(),
    this.fromAmount = const Value.absent(),
    this.fromCurrencyCode = const Value.absent(),
    this.toAmount = const Value.absent(),
    this.toCurrencyCode = const Value.absent(),
    this.date = const Value.absent(),
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransfersCompanion.insert({
    required String uid,
    required String created,
    required String modified,
    this.isRemoved = const Value.absent(),
    this.fromAccountUid = const Value.absent(),
    required String toAccountUid,
    required int fromAmount,
    required String fromCurrencyCode,
    required int toAmount,
    required String toCurrencyCode,
    required String date,
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       created = Value(created),
       modified = Value(modified),
       toAccountUid = Value(toAccountUid),
       fromAmount = Value(fromAmount),
       fromCurrencyCode = Value(fromCurrencyCode),
       toAmount = Value(toAmount),
       toCurrencyCode = Value(toCurrencyCode),
       date = Value(date);
  static Insertable<Transfer> custom({
    Expression<String>? uid,
    Expression<String>? created,
    Expression<String>? modified,
    Expression<bool>? isRemoved,
    Expression<String>? fromAccountUid,
    Expression<String>? toAccountUid,
    Expression<int>? fromAmount,
    Expression<String>? fromCurrencyCode,
    Expression<int>? toAmount,
    Expression<String>? toCurrencyCode,
    Expression<String>? date,
    Expression<String>? comment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (created != null) 'created': created,
      if (modified != null) 'modified': modified,
      if (isRemoved != null) 'is_removed': isRemoved,
      if (fromAccountUid != null) 'from_account_uid': fromAccountUid,
      if (toAccountUid != null) 'to_account_uid': toAccountUid,
      if (fromAmount != null) 'from_amount': fromAmount,
      if (fromCurrencyCode != null) 'from_currency_code': fromCurrencyCode,
      if (toAmount != null) 'to_amount': toAmount,
      if (toCurrencyCode != null) 'to_currency_code': toCurrencyCode,
      if (date != null) 'date': date,
      if (comment != null) 'comment': comment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransfersCompanion copyWith({
    Value<String>? uid,
    Value<String>? created,
    Value<String>? modified,
    Value<bool>? isRemoved,
    Value<String?>? fromAccountUid,
    Value<String>? toAccountUid,
    Value<int>? fromAmount,
    Value<String>? fromCurrencyCode,
    Value<int>? toAmount,
    Value<String>? toCurrencyCode,
    Value<String>? date,
    Value<String>? comment,
    Value<int>? rowid,
  }) {
    return TransfersCompanion(
      uid: uid ?? this.uid,
      created: created ?? this.created,
      modified: modified ?? this.modified,
      isRemoved: isRemoved ?? this.isRemoved,
      fromAccountUid: fromAccountUid ?? this.fromAccountUid,
      toAccountUid: toAccountUid ?? this.toAccountUid,
      fromAmount: fromAmount ?? this.fromAmount,
      fromCurrencyCode: fromCurrencyCode ?? this.fromCurrencyCode,
      toAmount: toAmount ?? this.toAmount,
      toCurrencyCode: toCurrencyCode ?? this.toCurrencyCode,
      date: date ?? this.date,
      comment: comment ?? this.comment,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (created.present) {
      map['created'] = Variable<String>(created.value);
    }
    if (modified.present) {
      map['modified'] = Variable<String>(modified.value);
    }
    if (isRemoved.present) {
      map['is_removed'] = Variable<bool>(isRemoved.value);
    }
    if (fromAccountUid.present) {
      map['from_account_uid'] = Variable<String>(fromAccountUid.value);
    }
    if (toAccountUid.present) {
      map['to_account_uid'] = Variable<String>(toAccountUid.value);
    }
    if (fromAmount.present) {
      map['from_amount'] = Variable<int>(fromAmount.value);
    }
    if (fromCurrencyCode.present) {
      map['from_currency_code'] = Variable<String>(fromCurrencyCode.value);
    }
    if (toAmount.present) {
      map['to_amount'] = Variable<int>(toAmount.value);
    }
    if (toCurrencyCode.present) {
      map['to_currency_code'] = Variable<String>(toCurrencyCode.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransfersCompanion(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('fromAccountUid: $fromAccountUid, ')
          ..write('toAccountUid: $toAccountUid, ')
          ..write('fromAmount: $fromAmount, ')
          ..write('fromCurrencyCode: $fromCurrencyCode, ')
          ..write('toAmount: $toAmount, ')
          ..write('toCurrencyCode: $toCurrencyCode, ')
          ..write('date: $date, ')
          ..write('comment: $comment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RatesTable extends Rates with TableInfo<$RatesTable, Rate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fromCodeMeta = const VerificationMeta(
    'fromCode',
  );
  @override
  late final GeneratedColumn<String> fromCode = GeneratedColumn<String>(
    'from_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toCodeMeta = const VerificationMeta('toCode');
  @override
  late final GeneratedColumn<String> toCode = GeneratedColumn<String>(
    'to_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<String> modified = GeneratedColumn<String>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fromCode,
    toCode,
    value,
    modified,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('from_code')) {
      context.handle(
        _fromCodeMeta,
        fromCode.isAcceptableOrUnknown(data['from_code']!, _fromCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_fromCodeMeta);
    }
    if (data.containsKey('to_code')) {
      context.handle(
        _toCodeMeta,
        toCode.isAcceptableOrUnknown(data['to_code']!, _toCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_toCodeMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromCode, toCode};
  @override
  Rate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rate(
      fromCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_code'],
      )!,
      toCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_code'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $RatesTable createAlias(String alias) {
    return $RatesTable(attachedDatabase, alias);
  }
}

class Rate extends DataClass implements Insertable<Rate> {
  final String fromCode;
  final String toCode;
  final double value;
  final String modified;

  /// `api`, `manual` or `import`.
  final String source;
  const Rate({
    required this.fromCode,
    required this.toCode,
    required this.value,
    required this.modified,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_code'] = Variable<String>(fromCode);
    map['to_code'] = Variable<String>(toCode);
    map['value'] = Variable<double>(value);
    map['modified'] = Variable<String>(modified);
    map['source'] = Variable<String>(source);
    return map;
  }

  RatesCompanion toCompanion(bool nullToAbsent) {
    return RatesCompanion(
      fromCode: Value(fromCode),
      toCode: Value(toCode),
      value: Value(value),
      modified: Value(modified),
      source: Value(source),
    );
  }

  factory Rate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rate(
      fromCode: serializer.fromJson<String>(json['fromCode']),
      toCode: serializer.fromJson<String>(json['toCode']),
      value: serializer.fromJson<double>(json['value']),
      modified: serializer.fromJson<String>(json['modified']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fromCode': serializer.toJson<String>(fromCode),
      'toCode': serializer.toJson<String>(toCode),
      'value': serializer.toJson<double>(value),
      'modified': serializer.toJson<String>(modified),
      'source': serializer.toJson<String>(source),
    };
  }

  Rate copyWith({
    String? fromCode,
    String? toCode,
    double? value,
    String? modified,
    String? source,
  }) => Rate(
    fromCode: fromCode ?? this.fromCode,
    toCode: toCode ?? this.toCode,
    value: value ?? this.value,
    modified: modified ?? this.modified,
    source: source ?? this.source,
  );
  Rate copyWithCompanion(RatesCompanion data) {
    return Rate(
      fromCode: data.fromCode.present ? data.fromCode.value : this.fromCode,
      toCode: data.toCode.present ? data.toCode.value : this.toCode,
      value: data.value.present ? data.value.value : this.value,
      modified: data.modified.present ? data.modified.value : this.modified,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rate(')
          ..write('fromCode: $fromCode, ')
          ..write('toCode: $toCode, ')
          ..write('value: $value, ')
          ..write('modified: $modified, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(fromCode, toCode, value, modified, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rate &&
          other.fromCode == this.fromCode &&
          other.toCode == this.toCode &&
          other.value == this.value &&
          other.modified == this.modified &&
          other.source == this.source);
}

class RatesCompanion extends UpdateCompanion<Rate> {
  final Value<String> fromCode;
  final Value<String> toCode;
  final Value<double> value;
  final Value<String> modified;
  final Value<String> source;
  final Value<int> rowid;
  const RatesCompanion({
    this.fromCode = const Value.absent(),
    this.toCode = const Value.absent(),
    this.value = const Value.absent(),
    this.modified = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RatesCompanion.insert({
    required String fromCode,
    required String toCode,
    required double value,
    required String modified,
    required String source,
    this.rowid = const Value.absent(),
  }) : fromCode = Value(fromCode),
       toCode = Value(toCode),
       value = Value(value),
       modified = Value(modified),
       source = Value(source);
  static Insertable<Rate> custom({
    Expression<String>? fromCode,
    Expression<String>? toCode,
    Expression<double>? value,
    Expression<String>? modified,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromCode != null) 'from_code': fromCode,
      if (toCode != null) 'to_code': toCode,
      if (value != null) 'value': value,
      if (modified != null) 'modified': modified,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RatesCompanion copyWith({
    Value<String>? fromCode,
    Value<String>? toCode,
    Value<double>? value,
    Value<String>? modified,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return RatesCompanion(
      fromCode: fromCode ?? this.fromCode,
      toCode: toCode ?? this.toCode,
      value: value ?? this.value,
      modified: modified ?? this.modified,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromCode.present) {
      map['from_code'] = Variable<String>(fromCode.value);
    }
    if (toCode.present) {
      map['to_code'] = Variable<String>(toCode.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (modified.present) {
      map['modified'] = Variable<String>(modified.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RatesCompanion(')
          ..write('fromCode: $fromCode, ')
          ..write('toCode: $toCode, ')
          ..write('value: $value, ')
          ..write('modified: $modified, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<String> created = GeneratedColumn<String>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<String> modified = GeneratedColumn<String>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRemovedMeta = const VerificationMeta(
    'isRemoved',
  );
  @override
  late final GeneratedColumn<bool> isRemoved = GeneratedColumn<bool>(
    'is_removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountUidMeta = const VerificationMeta(
    'accountUid',
  );
  @override
  late final GeneratedColumn<String> accountUid = GeneratedColumn<String>(
    'account_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryUidMeta = const VerificationMeta(
    'categoryUid',
  );
  @override
  late final GeneratedColumn<String> categoryUid = GeneratedColumn<String>(
    'category_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addAutomaticallyMeta = const VerificationMeta(
    'addAutomatically',
  );
  @override
  late final GeneratedColumn<bool> addAutomatically = GeneratedColumn<bool>(
    'add_automatically',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("add_automatically" IN (0, 1))',
    ),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastAddedDateMeta = const VerificationMeta(
    'lastAddedDate',
  );
  @override
  late final GeneratedColumn<String> lastAddedDate = GeneratedColumn<String>(
    'last_added_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    created,
    modified,
    isRemoved,
    kind,
    title,
    type,
    accountUid,
    categoryUid,
    amount,
    currencyCode,
    period,
    startDate,
    time,
    endDate,
    addAutomatically,
    enabled,
    lastAddedDate,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('is_removed')) {
      context.handle(
        _isRemovedMeta,
        isRemoved.isAcceptableOrUnknown(data['is_removed']!, _isRemovedMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('account_uid')) {
      context.handle(
        _accountUidMeta,
        accountUid.isAcceptableOrUnknown(data['account_uid']!, _accountUidMeta),
      );
    }
    if (data.containsKey('category_uid')) {
      context.handle(
        _categoryUidMeta,
        categoryUid.isAcceptableOrUnknown(
          data['category_uid']!,
          _categoryUidMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('add_automatically')) {
      context.handle(
        _addAutomaticallyMeta,
        addAutomatically.isAcceptableOrUnknown(
          data['add_automatically']!,
          _addAutomaticallyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_addAutomaticallyMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('last_added_date')) {
      context.handle(
        _lastAddedDateMeta,
        lastAddedDate.isAcceptableOrUnknown(
          data['last_added_date']!,
          _lastAddedDateMeta,
        ),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified'],
      )!,
      isRemoved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_removed'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      accountUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_uid'],
      ),
      categoryUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_uid'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      ),
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      addAutomatically: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}add_automatically'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      lastAddedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_added_date'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final String uid;
  final String created;
  final String modified;
  final bool isRemoved;

  /// `reminding` or `regularPayment`.
  final String kind;
  final String title;

  /// `Expense` or `Income`.
  final String type;
  final String? accountUid;
  final String? categoryUid;

  /// Minor units of [currencyCode].
  final int? amount;
  final String? currencyCode;

  /// `Once`, `Day`, `Week`, `Month`, `Quarter` or `Year`.
  final String period;

  /// Local calendar date `YYYY-MM-DD`.
  final String startDate;

  /// Local time `HH:mm`.
  final String time;
  final String? endDate;
  final bool addAutomatically;
  final bool enabled;
  final String? lastAddedDate;
  final String comment;
  const Reminder({
    required this.uid,
    required this.created,
    required this.modified,
    required this.isRemoved,
    required this.kind,
    required this.title,
    required this.type,
    this.accountUid,
    this.categoryUid,
    this.amount,
    this.currencyCode,
    required this.period,
    required this.startDate,
    required this.time,
    this.endDate,
    required this.addAutomatically,
    required this.enabled,
    this.lastAddedDate,
    required this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['created'] = Variable<String>(created);
    map['modified'] = Variable<String>(modified);
    map['is_removed'] = Variable<bool>(isRemoved);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || accountUid != null) {
      map['account_uid'] = Variable<String>(accountUid);
    }
    if (!nullToAbsent || categoryUid != null) {
      map['category_uid'] = Variable<String>(categoryUid);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || currencyCode != null) {
      map['currency_code'] = Variable<String>(currencyCode);
    }
    map['period'] = Variable<String>(period);
    map['start_date'] = Variable<String>(startDate);
    map['time'] = Variable<String>(time);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['add_automatically'] = Variable<bool>(addAutomatically);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || lastAddedDate != null) {
      map['last_added_date'] = Variable<String>(lastAddedDate);
    }
    map['comment'] = Variable<String>(comment);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      uid: Value(uid),
      created: Value(created),
      modified: Value(modified),
      isRemoved: Value(isRemoved),
      kind: Value(kind),
      title: Value(title),
      type: Value(type),
      accountUid: accountUid == null && nullToAbsent
          ? const Value.absent()
          : Value(accountUid),
      categoryUid: categoryUid == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryUid),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      currencyCode: currencyCode == null && nullToAbsent
          ? const Value.absent()
          : Value(currencyCode),
      period: Value(period),
      startDate: Value(startDate),
      time: Value(time),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      addAutomatically: Value(addAutomatically),
      enabled: Value(enabled),
      lastAddedDate: lastAddedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAddedDate),
      comment: Value(comment),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      uid: serializer.fromJson<String>(json['uid']),
      created: serializer.fromJson<String>(json['created']),
      modified: serializer.fromJson<String>(json['modified']),
      isRemoved: serializer.fromJson<bool>(json['isRemoved']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      accountUid: serializer.fromJson<String?>(json['accountUid']),
      categoryUid: serializer.fromJson<String?>(json['categoryUid']),
      amount: serializer.fromJson<int?>(json['amount']),
      currencyCode: serializer.fromJson<String?>(json['currencyCode']),
      period: serializer.fromJson<String>(json['period']),
      startDate: serializer.fromJson<String>(json['startDate']),
      time: serializer.fromJson<String>(json['time']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      addAutomatically: serializer.fromJson<bool>(json['addAutomatically']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      lastAddedDate: serializer.fromJson<String?>(json['lastAddedDate']),
      comment: serializer.fromJson<String>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'created': serializer.toJson<String>(created),
      'modified': serializer.toJson<String>(modified),
      'isRemoved': serializer.toJson<bool>(isRemoved),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'accountUid': serializer.toJson<String?>(accountUid),
      'categoryUid': serializer.toJson<String?>(categoryUid),
      'amount': serializer.toJson<int?>(amount),
      'currencyCode': serializer.toJson<String?>(currencyCode),
      'period': serializer.toJson<String>(period),
      'startDate': serializer.toJson<String>(startDate),
      'time': serializer.toJson<String>(time),
      'endDate': serializer.toJson<String?>(endDate),
      'addAutomatically': serializer.toJson<bool>(addAutomatically),
      'enabled': serializer.toJson<bool>(enabled),
      'lastAddedDate': serializer.toJson<String?>(lastAddedDate),
      'comment': serializer.toJson<String>(comment),
    };
  }

  Reminder copyWith({
    String? uid,
    String? created,
    String? modified,
    bool? isRemoved,
    String? kind,
    String? title,
    String? type,
    Value<String?> accountUid = const Value.absent(),
    Value<String?> categoryUid = const Value.absent(),
    Value<int?> amount = const Value.absent(),
    Value<String?> currencyCode = const Value.absent(),
    String? period,
    String? startDate,
    String? time,
    Value<String?> endDate = const Value.absent(),
    bool? addAutomatically,
    bool? enabled,
    Value<String?> lastAddedDate = const Value.absent(),
    String? comment,
  }) => Reminder(
    uid: uid ?? this.uid,
    created: created ?? this.created,
    modified: modified ?? this.modified,
    isRemoved: isRemoved ?? this.isRemoved,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    type: type ?? this.type,
    accountUid: accountUid.present ? accountUid.value : this.accountUid,
    categoryUid: categoryUid.present ? categoryUid.value : this.categoryUid,
    amount: amount.present ? amount.value : this.amount,
    currencyCode: currencyCode.present ? currencyCode.value : this.currencyCode,
    period: period ?? this.period,
    startDate: startDate ?? this.startDate,
    time: time ?? this.time,
    endDate: endDate.present ? endDate.value : this.endDate,
    addAutomatically: addAutomatically ?? this.addAutomatically,
    enabled: enabled ?? this.enabled,
    lastAddedDate: lastAddedDate.present
        ? lastAddedDate.value
        : this.lastAddedDate,
    comment: comment ?? this.comment,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      uid: data.uid.present ? data.uid.value : this.uid,
      created: data.created.present ? data.created.value : this.created,
      modified: data.modified.present ? data.modified.value : this.modified,
      isRemoved: data.isRemoved.present ? data.isRemoved.value : this.isRemoved,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      accountUid: data.accountUid.present
          ? data.accountUid.value
          : this.accountUid,
      categoryUid: data.categoryUid.present
          ? data.categoryUid.value
          : this.categoryUid,
      amount: data.amount.present ? data.amount.value : this.amount,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      period: data.period.present ? data.period.value : this.period,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      time: data.time.present ? data.time.value : this.time,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      addAutomatically: data.addAutomatically.present
          ? data.addAutomatically.value
          : this.addAutomatically,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      lastAddedDate: data.lastAddedDate.present
          ? data.lastAddedDate.value
          : this.lastAddedDate,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('accountUid: $accountUid, ')
          ..write('categoryUid: $categoryUid, ')
          ..write('amount: $amount, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('period: $period, ')
          ..write('startDate: $startDate, ')
          ..write('time: $time, ')
          ..write('endDate: $endDate, ')
          ..write('addAutomatically: $addAutomatically, ')
          ..write('enabled: $enabled, ')
          ..write('lastAddedDate: $lastAddedDate, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    created,
    modified,
    isRemoved,
    kind,
    title,
    type,
    accountUid,
    categoryUid,
    amount,
    currencyCode,
    period,
    startDate,
    time,
    endDate,
    addAutomatically,
    enabled,
    lastAddedDate,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.uid == this.uid &&
          other.created == this.created &&
          other.modified == this.modified &&
          other.isRemoved == this.isRemoved &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.type == this.type &&
          other.accountUid == this.accountUid &&
          other.categoryUid == this.categoryUid &&
          other.amount == this.amount &&
          other.currencyCode == this.currencyCode &&
          other.period == this.period &&
          other.startDate == this.startDate &&
          other.time == this.time &&
          other.endDate == this.endDate &&
          other.addAutomatically == this.addAutomatically &&
          other.enabled == this.enabled &&
          other.lastAddedDate == this.lastAddedDate &&
          other.comment == this.comment);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<String> uid;
  final Value<String> created;
  final Value<String> modified;
  final Value<bool> isRemoved;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> type;
  final Value<String?> accountUid;
  final Value<String?> categoryUid;
  final Value<int?> amount;
  final Value<String?> currencyCode;
  final Value<String> period;
  final Value<String> startDate;
  final Value<String> time;
  final Value<String?> endDate;
  final Value<bool> addAutomatically;
  final Value<bool> enabled;
  final Value<String?> lastAddedDate;
  final Value<String> comment;
  final Value<int> rowid;
  const RemindersCompanion({
    this.uid = const Value.absent(),
    this.created = const Value.absent(),
    this.modified = const Value.absent(),
    this.isRemoved = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.accountUid = const Value.absent(),
    this.categoryUid = const Value.absent(),
    this.amount = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.period = const Value.absent(),
    this.startDate = const Value.absent(),
    this.time = const Value.absent(),
    this.endDate = const Value.absent(),
    this.addAutomatically = const Value.absent(),
    this.enabled = const Value.absent(),
    this.lastAddedDate = const Value.absent(),
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String uid,
    required String created,
    required String modified,
    this.isRemoved = const Value.absent(),
    required String kind,
    required String title,
    required String type,
    this.accountUid = const Value.absent(),
    this.categoryUid = const Value.absent(),
    this.amount = const Value.absent(),
    this.currencyCode = const Value.absent(),
    required String period,
    required String startDate,
    required String time,
    this.endDate = const Value.absent(),
    required bool addAutomatically,
    this.enabled = const Value.absent(),
    this.lastAddedDate = const Value.absent(),
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       created = Value(created),
       modified = Value(modified),
       kind = Value(kind),
       title = Value(title),
       type = Value(type),
       period = Value(period),
       startDate = Value(startDate),
       time = Value(time),
       addAutomatically = Value(addAutomatically);
  static Insertable<Reminder> custom({
    Expression<String>? uid,
    Expression<String>? created,
    Expression<String>? modified,
    Expression<bool>? isRemoved,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? type,
    Expression<String>? accountUid,
    Expression<String>? categoryUid,
    Expression<int>? amount,
    Expression<String>? currencyCode,
    Expression<String>? period,
    Expression<String>? startDate,
    Expression<String>? time,
    Expression<String>? endDate,
    Expression<bool>? addAutomatically,
    Expression<bool>? enabled,
    Expression<String>? lastAddedDate,
    Expression<String>? comment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (created != null) 'created': created,
      if (modified != null) 'modified': modified,
      if (isRemoved != null) 'is_removed': isRemoved,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (accountUid != null) 'account_uid': accountUid,
      if (categoryUid != null) 'category_uid': categoryUid,
      if (amount != null) 'amount': amount,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (period != null) 'period': period,
      if (startDate != null) 'start_date': startDate,
      if (time != null) 'time': time,
      if (endDate != null) 'end_date': endDate,
      if (addAutomatically != null) 'add_automatically': addAutomatically,
      if (enabled != null) 'enabled': enabled,
      if (lastAddedDate != null) 'last_added_date': lastAddedDate,
      if (comment != null) 'comment': comment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? uid,
    Value<String>? created,
    Value<String>? modified,
    Value<bool>? isRemoved,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? type,
    Value<String?>? accountUid,
    Value<String?>? categoryUid,
    Value<int?>? amount,
    Value<String?>? currencyCode,
    Value<String>? period,
    Value<String>? startDate,
    Value<String>? time,
    Value<String?>? endDate,
    Value<bool>? addAutomatically,
    Value<bool>? enabled,
    Value<String?>? lastAddedDate,
    Value<String>? comment,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      uid: uid ?? this.uid,
      created: created ?? this.created,
      modified: modified ?? this.modified,
      isRemoved: isRemoved ?? this.isRemoved,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      type: type ?? this.type,
      accountUid: accountUid ?? this.accountUid,
      categoryUid: categoryUid ?? this.categoryUid,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      time: time ?? this.time,
      endDate: endDate ?? this.endDate,
      addAutomatically: addAutomatically ?? this.addAutomatically,
      enabled: enabled ?? this.enabled,
      lastAddedDate: lastAddedDate ?? this.lastAddedDate,
      comment: comment ?? this.comment,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (created.present) {
      map['created'] = Variable<String>(created.value);
    }
    if (modified.present) {
      map['modified'] = Variable<String>(modified.value);
    }
    if (isRemoved.present) {
      map['is_removed'] = Variable<bool>(isRemoved.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (accountUid.present) {
      map['account_uid'] = Variable<String>(accountUid.value);
    }
    if (categoryUid.present) {
      map['category_uid'] = Variable<String>(categoryUid.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (addAutomatically.present) {
      map['add_automatically'] = Variable<bool>(addAutomatically.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (lastAddedDate.present) {
      map['last_added_date'] = Variable<String>(lastAddedDate.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('uid: $uid, ')
          ..write('created: $created, ')
          ..write('modified: $modified, ')
          ..write('isRemoved: $isRemoved, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('accountUid: $accountUid, ')
          ..write('categoryUid: $categoryUid, ')
          ..write('amount: $amount, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('period: $period, ')
          ..write('startDate: $startDate, ')
          ..write('time: $time, ')
          ..write('endDate: $endDate, ')
          ..write('addAutomatically: $addAutomatically, ')
          ..write('enabled: $enabled, ')
          ..write('lastAddedDate: $lastAddedDate, ')
          ..write('comment: $comment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudRowsTable extends CloudRows
    with TableInfo<$CloudRowsTable, CloudRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tableName_Meta = const VerificationMeta(
    'tableName_',
  );
  @override
  late final GeneratedColumn<String> tableName_ = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<String> modified = GeneratedColumn<String>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tableName_, uid, modified];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CloudRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('table_name')) {
      context.handle(
        _tableName_Meta,
        tableName_.isAcceptableOrUnknown(data['table_name']!, _tableName_Meta),
      );
    } else if (isInserting) {
      context.missing(_tableName_Meta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tableName_, uid};
  @override
  CloudRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudRow(
      tableName_: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified'],
      )!,
    );
  }

  @override
  $CloudRowsTable createAlias(String alias) {
    return $CloudRowsTable(attachedDatabase, alias);
  }
}

class CloudRow extends DataClass implements Insertable<CloudRow> {
  final String tableName_;
  final String uid;
  final String modified;
  const CloudRow({
    required this.tableName_,
    required this.uid,
    required this.modified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['table_name'] = Variable<String>(tableName_);
    map['uid'] = Variable<String>(uid);
    map['modified'] = Variable<String>(modified);
    return map;
  }

  CloudRowsCompanion toCompanion(bool nullToAbsent) {
    return CloudRowsCompanion(
      tableName_: Value(tableName_),
      uid: Value(uid),
      modified: Value(modified),
    );
  }

  factory CloudRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudRow(
      tableName_: serializer.fromJson<String>(json['tableName_']),
      uid: serializer.fromJson<String>(json['uid']),
      modified: serializer.fromJson<String>(json['modified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tableName_': serializer.toJson<String>(tableName_),
      'uid': serializer.toJson<String>(uid),
      'modified': serializer.toJson<String>(modified),
    };
  }

  CloudRow copyWith({String? tableName_, String? uid, String? modified}) =>
      CloudRow(
        tableName_: tableName_ ?? this.tableName_,
        uid: uid ?? this.uid,
        modified: modified ?? this.modified,
      );
  CloudRow copyWithCompanion(CloudRowsCompanion data) {
    return CloudRow(
      tableName_: data.tableName_.present
          ? data.tableName_.value
          : this.tableName_,
      uid: data.uid.present ? data.uid.value : this.uid,
      modified: data.modified.present ? data.modified.value : this.modified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudRow(')
          ..write('tableName_: $tableName_, ')
          ..write('uid: $uid, ')
          ..write('modified: $modified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tableName_, uid, modified);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudRow &&
          other.tableName_ == this.tableName_ &&
          other.uid == this.uid &&
          other.modified == this.modified);
}

class CloudRowsCompanion extends UpdateCompanion<CloudRow> {
  final Value<String> tableName_;
  final Value<String> uid;
  final Value<String> modified;
  final Value<int> rowid;
  const CloudRowsCompanion({
    this.tableName_ = const Value.absent(),
    this.uid = const Value.absent(),
    this.modified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudRowsCompanion.insert({
    required String tableName_,
    required String uid,
    required String modified,
    this.rowid = const Value.absent(),
  }) : tableName_ = Value(tableName_),
       uid = Value(uid),
       modified = Value(modified);
  static Insertable<CloudRow> custom({
    Expression<String>? tableName_,
    Expression<String>? uid,
    Expression<String>? modified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tableName_ != null) 'table_name': tableName_,
      if (uid != null) 'uid': uid,
      if (modified != null) 'modified': modified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudRowsCompanion copyWith({
    Value<String>? tableName_,
    Value<String>? uid,
    Value<String>? modified,
    Value<int>? rowid,
  }) {
    return CloudRowsCompanion(
      tableName_: tableName_ ?? this.tableName_,
      uid: uid ?? this.uid,
      modified: modified ?? this.modified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tableName_.present) {
      map['table_name'] = Variable<String>(tableName_.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (modified.present) {
      map['modified'] = Variable<String>(modified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudRowsCompanion(')
          ..write('tableName_: $tableName_, ')
          ..write('uid: $uid, ')
          ..write('modified: $modified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TxnsTable txns = $TxnsTable(this);
  late final $TransfersTable transfers = $TransfersTable(this);
  late final $RatesTable rates = $RatesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $CloudRowsTable cloudRows = $CloudRowsTable(this);
  late final Index txnsDate = Index(
    'txns_date',
    'CREATE INDEX txns_date ON txns (date)',
  );
  late final Index txnsAccount = Index(
    'txns_account',
    'CREATE INDEX txns_account ON txns (account_uid)',
  );
  late final Index transfersDate = Index(
    'transfers_date',
    'CREATE INDEX transfers_date ON transfers (date)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    categories,
    txns,
    transfers,
    rates,
    settings,
    reminders,
    cloudRows,
    txnsDate,
    txnsAccount,
    transfersDate,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String uid,
  required String created,
  required String modified,
  Value<bool> isRemoved,
  required String title,
  required String icon,
  required int color,
  required String currencyCode,
  Value<bool> ignoreInBalance,
  Value<bool> isArchived,
  Value<String?> comment,
  Value<int> position,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> uid,
  Value<String> created,
  Value<String> modified,
  Value<bool> isRemoved,
  Value<String> title,
  Value<String> icon,
  Value<int> color,
  Value<String> currencyCode,
  Value<bool> ignoreInBalance,
  Value<bool> isArchived,
  Value<String?> comment,
  Value<int> position,
  Value<int> rowid,
});

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ignoreInBalance => $composableBuilder(
    column: $table.ignoreInBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ignoreInBalance => $composableBuilder(
    column: $table.ignoreInBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<String> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<bool> get isRemoved =>
      $composableBuilder(column: $table.isRemoved, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ignoreInBalance => $composableBuilder(
    column: $table.ignoreInBalance,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> created = const Value.absent(),
                Value<String> modified = const Value.absent(),
                Value<bool> isRemoved = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<bool> ignoreInBalance = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                title: title,
                icon: icon,
                color: color,
                currencyCode: currencyCode,
                ignoreInBalance: ignoreInBalance,
                isArchived: isArchived,
                comment: comment,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String created,
                required String modified,
                Value<bool> isRemoved = const Value.absent(),
                required String title,
                required String icon,
                required int color,
                required String currencyCode,
                Value<bool> ignoreInBalance = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                title: title,
                icon: icon,
                color: color,
                currencyCode: currencyCode,
                ignoreInBalance: ignoreInBalance,
                isArchived: isArchived,
                comment: comment,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  BaseReferences<_$AppDatabase, $AccountsTable, Account>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String uid,
  required String created,
  required String modified,
  Value<bool> isRemoved,
  required String type,
  required String title,
  required String icon,
  required int color,
  Value<int?> limitAmount,
  Value<int> position,
  Value<int> useCount,
  Value<String?> lastUse,
  Value<bool> isArchived,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> uid,
  Value<String> created,
  Value<String> modified,
  Value<bool> isRemoved,
  Value<String> type,
  Value<String> title,
  Value<String> icon,
  Value<int> color,
  Value<int?> limitAmount,
  Value<int> position,
  Value<int> useCount,
  Value<String?> lastUse,
  Value<bool> isArchived,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastUse => $composableBuilder(
    column: $table.lastUse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastUse => $composableBuilder(
    column: $table.lastUse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<String> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<bool> get isRemoved =>
      $composableBuilder(column: $table.isRemoved, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get useCount =>
      $composableBuilder(column: $table.useCount, builder: (column) => column);

  GeneratedColumn<String> get lastUse =>
      $composableBuilder(column: $table.lastUse, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> created = const Value.absent(),
                Value<String> modified = const Value.absent(),
                Value<bool> isRemoved = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int?> limitAmount = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<String?> lastUse = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                type: type,
                title: title,
                icon: icon,
                color: color,
                limitAmount: limitAmount,
                position: position,
                useCount: useCount,
                lastUse: lastUse,
                isArchived: isArchived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String created,
                required String modified,
                Value<bool> isRemoved = const Value.absent(),
                required String type,
                required String title,
                required String icon,
                required int color,
                Value<int?> limitAmount = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<String?> lastUse = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                type: type,
                title: title,
                icon: icon,
                color: color,
                limitAmount: limitAmount,
                position: position,
                useCount: useCount,
                lastUse: lastUse,
                isArchived: isArchived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  BaseReferences<_$AppDatabase, $CategoriesTable, Category>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$TxnsTableCreateCompanionBuilder = TxnsCompanion Function({
  required String uid,
  required String created,
  required String modified,
  Value<bool> isRemoved,
  required String type,
  required String accountUid,
  Value<String?> categoryUid,
  required String date,
  required int amountInAccountCurrency,
  required String accountCurrencyCode,
  Value<int?> amountInRealCurrency,
  Value<String?> realCurrencyCode,
  required int amountInDefaultCurrency,
  Value<String> comment,
  Value<int> rowid,
});
typedef $$TxnsTableUpdateCompanionBuilder = TxnsCompanion Function({
  Value<String> uid,
  Value<String> created,
  Value<String> modified,
  Value<bool> isRemoved,
  Value<String> type,
  Value<String> accountUid,
  Value<String?> categoryUid,
  Value<String> date,
  Value<int> amountInAccountCurrency,
  Value<String> accountCurrencyCode,
  Value<int?> amountInRealCurrency,
  Value<String?> realCurrencyCode,
  Value<int> amountInDefaultCurrency,
  Value<String> comment,
  Value<int> rowid,
});

class $$TxnsTableFilterComposer extends Composer<_$AppDatabase, $TxnsTable> {
  $$TxnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountUid => $composableBuilder(
    column: $table.accountUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryUid => $composableBuilder(
    column: $table.categoryUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountInAccountCurrency => $composableBuilder(
    column: $table.amountInAccountCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountCurrencyCode => $composableBuilder(
    column: $table.accountCurrencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountInRealCurrency => $composableBuilder(
    column: $table.amountInRealCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realCurrencyCode => $composableBuilder(
    column: $table.realCurrencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountInDefaultCurrency => $composableBuilder(
    column: $table.amountInDefaultCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TxnsTableOrderingComposer extends Composer<_$AppDatabase, $TxnsTable> {
  $$TxnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountUid => $composableBuilder(
    column: $table.accountUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryUid => $composableBuilder(
    column: $table.categoryUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountInAccountCurrency => $composableBuilder(
    column: $table.amountInAccountCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountCurrencyCode => $composableBuilder(
    column: $table.accountCurrencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountInRealCurrency => $composableBuilder(
    column: $table.amountInRealCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realCurrencyCode => $composableBuilder(
    column: $table.realCurrencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountInDefaultCurrency => $composableBuilder(
    column: $table.amountInDefaultCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TxnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TxnsTable> {
  $$TxnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<String> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<bool> get isRemoved =>
      $composableBuilder(column: $table.isRemoved, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get accountUid => $composableBuilder(
    column: $table.accountUid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryUid => $composableBuilder(
    column: $table.categoryUid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amountInAccountCurrency => $composableBuilder(
    column: $table.amountInAccountCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountCurrencyCode => $composableBuilder(
    column: $table.accountCurrencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountInRealCurrency => $composableBuilder(
    column: $table.amountInRealCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get realCurrencyCode => $composableBuilder(
    column: $table.realCurrencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountInDefaultCurrency => $composableBuilder(
    column: $table.amountInDefaultCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);
}

class $$TxnsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TxnsTable,
          Txn,
          $$TxnsTableFilterComposer,
          $$TxnsTableOrderingComposer,
          $$TxnsTableAnnotationComposer,
          $$TxnsTableCreateCompanionBuilder,
          $$TxnsTableUpdateCompanionBuilder,
          (Txn, BaseReferences<_$AppDatabase, $TxnsTable, Txn>),
          Txn,
          PrefetchHooks Function()
        > {
  $$TxnsTableTableManager(_$AppDatabase db, $TxnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TxnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TxnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TxnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> created = const Value.absent(),
                Value<String> modified = const Value.absent(),
                Value<bool> isRemoved = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> accountUid = const Value.absent(),
                Value<String?> categoryUid = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> amountInAccountCurrency = const Value.absent(),
                Value<String> accountCurrencyCode = const Value.absent(),
                Value<int?> amountInRealCurrency = const Value.absent(),
                Value<String?> realCurrencyCode = const Value.absent(),
                Value<int> amountInDefaultCurrency = const Value.absent(),
                Value<String> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TxnsCompanion(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                type: type,
                accountUid: accountUid,
                categoryUid: categoryUid,
                date: date,
                amountInAccountCurrency: amountInAccountCurrency,
                accountCurrencyCode: accountCurrencyCode,
                amountInRealCurrency: amountInRealCurrency,
                realCurrencyCode: realCurrencyCode,
                amountInDefaultCurrency: amountInDefaultCurrency,
                comment: comment,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String created,
                required String modified,
                Value<bool> isRemoved = const Value.absent(),
                required String type,
                required String accountUid,
                Value<String?> categoryUid = const Value.absent(),
                required String date,
                required int amountInAccountCurrency,
                required String accountCurrencyCode,
                Value<int?> amountInRealCurrency = const Value.absent(),
                Value<String?> realCurrencyCode = const Value.absent(),
                required int amountInDefaultCurrency,
                Value<String> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TxnsCompanion.insert(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                type: type,
                accountUid: accountUid,
                categoryUid: categoryUid,
                date: date,
                amountInAccountCurrency: amountInAccountCurrency,
                accountCurrencyCode: accountCurrencyCode,
                amountInRealCurrency: amountInRealCurrency,
                realCurrencyCode: realCurrencyCode,
                amountInDefaultCurrency: amountInDefaultCurrency,
                comment: comment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TxnsTable, Txn>(table),
                  BaseReferences<_$AppDatabase, $TxnsTable, Txn>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TxnsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TxnsTable,
      Txn,
      $$TxnsTableFilterComposer,
      $$TxnsTableOrderingComposer,
      $$TxnsTableAnnotationComposer,
      $$TxnsTableCreateCompanionBuilder,
      $$TxnsTableUpdateCompanionBuilder,
      (Txn, BaseReferences<_$AppDatabase, $TxnsTable, Txn>),
      Txn,
      PrefetchHooks Function()
    >;
typedef $$TransfersTableCreateCompanionBuilder = TransfersCompanion Function({
  required String uid,
  required String created,
  required String modified,
  Value<bool> isRemoved,
  Value<String?> fromAccountUid,
  required String toAccountUid,
  required int fromAmount,
  required String fromCurrencyCode,
  required int toAmount,
  required String toCurrencyCode,
  required String date,
  Value<String> comment,
  Value<int> rowid,
});
typedef $$TransfersTableUpdateCompanionBuilder = TransfersCompanion Function({
  Value<String> uid,
  Value<String> created,
  Value<String> modified,
  Value<bool> isRemoved,
  Value<String?> fromAccountUid,
  Value<String> toAccountUid,
  Value<int> fromAmount,
  Value<String> fromCurrencyCode,
  Value<int> toAmount,
  Value<String> toCurrencyCode,
  Value<String> date,
  Value<String> comment,
  Value<int> rowid,
});

class $$TransfersTableFilterComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromAccountUid => $composableBuilder(
    column: $table.fromAccountUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAccountUid => $composableBuilder(
    column: $table.toAccountUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromAmount => $composableBuilder(
    column: $table.fromAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromCurrencyCode => $composableBuilder(
    column: $table.fromCurrencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toAmount => $composableBuilder(
    column: $table.toAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toCurrencyCode => $composableBuilder(
    column: $table.toCurrencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransfersTableOrderingComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromAccountUid => $composableBuilder(
    column: $table.fromAccountUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAccountUid => $composableBuilder(
    column: $table.toAccountUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromAmount => $composableBuilder(
    column: $table.fromAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromCurrencyCode => $composableBuilder(
    column: $table.fromCurrencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toAmount => $composableBuilder(
    column: $table.toAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toCurrencyCode => $composableBuilder(
    column: $table.toCurrencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransfersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<String> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<bool> get isRemoved =>
      $composableBuilder(column: $table.isRemoved, builder: (column) => column);

  GeneratedColumn<String> get fromAccountUid => $composableBuilder(
    column: $table.fromAccountUid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toAccountUid => $composableBuilder(
    column: $table.toAccountUid,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fromAmount => $composableBuilder(
    column: $table.fromAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromCurrencyCode => $composableBuilder(
    column: $table.fromCurrencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get toAmount =>
      $composableBuilder(column: $table.toAmount, builder: (column) => column);

  GeneratedColumn<String> get toCurrencyCode => $composableBuilder(
    column: $table.toCurrencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);
}

class $$TransfersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransfersTable,
          Transfer,
          $$TransfersTableFilterComposer,
          $$TransfersTableOrderingComposer,
          $$TransfersTableAnnotationComposer,
          $$TransfersTableCreateCompanionBuilder,
          $$TransfersTableUpdateCompanionBuilder,
          (Transfer, BaseReferences<_$AppDatabase, $TransfersTable, Transfer>),
          Transfer,
          PrefetchHooks Function()
        > {
  $$TransfersTableTableManager(_$AppDatabase db, $TransfersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransfersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransfersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> created = const Value.absent(),
                Value<String> modified = const Value.absent(),
                Value<bool> isRemoved = const Value.absent(),
                Value<String?> fromAccountUid = const Value.absent(),
                Value<String> toAccountUid = const Value.absent(),
                Value<int> fromAmount = const Value.absent(),
                Value<String> fromCurrencyCode = const Value.absent(),
                Value<int> toAmount = const Value.absent(),
                Value<String> toCurrencyCode = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransfersCompanion(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                fromAccountUid: fromAccountUid,
                toAccountUid: toAccountUid,
                fromAmount: fromAmount,
                fromCurrencyCode: fromCurrencyCode,
                toAmount: toAmount,
                toCurrencyCode: toCurrencyCode,
                date: date,
                comment: comment,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String created,
                required String modified,
                Value<bool> isRemoved = const Value.absent(),
                Value<String?> fromAccountUid = const Value.absent(),
                required String toAccountUid,
                required int fromAmount,
                required String fromCurrencyCode,
                required int toAmount,
                required String toCurrencyCode,
                required String date,
                Value<String> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransfersCompanion.insert(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                fromAccountUid: fromAccountUid,
                toAccountUid: toAccountUid,
                fromAmount: fromAmount,
                fromCurrencyCode: fromCurrencyCode,
                toAmount: toAmount,
                toCurrencyCode: toCurrencyCode,
                date: date,
                comment: comment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransfersTable, Transfer>(table),
                  BaseReferences<_$AppDatabase, $TransfersTable, Transfer>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransfersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransfersTable,
      Transfer,
      $$TransfersTableFilterComposer,
      $$TransfersTableOrderingComposer,
      $$TransfersTableAnnotationComposer,
      $$TransfersTableCreateCompanionBuilder,
      $$TransfersTableUpdateCompanionBuilder,
      (Transfer, BaseReferences<_$AppDatabase, $TransfersTable, Transfer>),
      Transfer,
      PrefetchHooks Function()
    >;
typedef $$RatesTableCreateCompanionBuilder = RatesCompanion Function({
  required String fromCode,
  required String toCode,
  required double value,
  required String modified,
  required String source,
  Value<int> rowid,
});
typedef $$RatesTableUpdateCompanionBuilder = RatesCompanion Function({
  Value<String> fromCode,
  Value<String> toCode,
  Value<double> value,
  Value<String> modified,
  Value<String> source,
  Value<int> rowid,
});

class $$RatesTableFilterComposer extends Composer<_$AppDatabase, $RatesTable> {
  $$RatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fromCode => $composableBuilder(
    column: $table.fromCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toCode => $composableBuilder(
    column: $table.toCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RatesTableOrderingComposer
    extends Composer<_$AppDatabase, $RatesTable> {
  $$RatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fromCode => $composableBuilder(
    column: $table.fromCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toCode => $composableBuilder(
    column: $table.toCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RatesTable> {
  $$RatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fromCode =>
      $composableBuilder(column: $table.fromCode, builder: (column) => column);

  GeneratedColumn<String> get toCode =>
      $composableBuilder(column: $table.toCode, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$RatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RatesTable,
          Rate,
          $$RatesTableFilterComposer,
          $$RatesTableOrderingComposer,
          $$RatesTableAnnotationComposer,
          $$RatesTableCreateCompanionBuilder,
          $$RatesTableUpdateCompanionBuilder,
          (Rate, BaseReferences<_$AppDatabase, $RatesTable, Rate>),
          Rate,
          PrefetchHooks Function()
        > {
  $$RatesTableTableManager(_$AppDatabase db, $RatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fromCode = const Value.absent(),
                Value<String> toCode = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> modified = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RatesCompanion(
                fromCode: fromCode,
                toCode: toCode,
                value: value,
                modified: modified,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fromCode,
                required String toCode,
                required double value,
                required String modified,
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => RatesCompanion.insert(
                fromCode: fromCode,
                toCode: toCode,
                value: value,
                modified: modified,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RatesTable, Rate>(table),
                  BaseReferences<_$AppDatabase, $RatesTable, Rate>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RatesTable,
      Rate,
      $$RatesTableFilterComposer,
      $$RatesTableOrderingComposer,
      $$RatesTableAnnotationComposer,
      $$RatesTableCreateCompanionBuilder,
      $$RatesTableUpdateCompanionBuilder,
      (Rate, BaseReferences<_$AppDatabase, $RatesTable, Rate>),
      Rate,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required String uid,
  required String created,
  required String modified,
  Value<bool> isRemoved,
  required String kind,
  required String title,
  required String type,
  Value<String?> accountUid,
  Value<String?> categoryUid,
  Value<int?> amount,
  Value<String?> currencyCode,
  required String period,
  required String startDate,
  required String time,
  Value<String?> endDate,
  required bool addAutomatically,
  Value<bool> enabled,
  Value<String?> lastAddedDate,
  Value<String> comment,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> uid,
  Value<String> created,
  Value<String> modified,
  Value<bool> isRemoved,
  Value<String> kind,
  Value<String> title,
  Value<String> type,
  Value<String?> accountUid,
  Value<String?> categoryUid,
  Value<int?> amount,
  Value<String?> currencyCode,
  Value<String> period,
  Value<String> startDate,
  Value<String> time,
  Value<String?> endDate,
  Value<bool> addAutomatically,
  Value<bool> enabled,
  Value<String?> lastAddedDate,
  Value<String> comment,
  Value<int> rowid,
});

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountUid => $composableBuilder(
    column: $table.accountUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryUid => $composableBuilder(
    column: $table.categoryUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get addAutomatically => $composableBuilder(
    column: $table.addAutomatically,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastAddedDate => $composableBuilder(
    column: $table.lastAddedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemoved => $composableBuilder(
    column: $table.isRemoved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountUid => $composableBuilder(
    column: $table.accountUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryUid => $composableBuilder(
    column: $table.categoryUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get addAutomatically => $composableBuilder(
    column: $table.addAutomatically,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastAddedDate => $composableBuilder(
    column: $table.lastAddedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<String> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<bool> get isRemoved =>
      $composableBuilder(column: $table.isRemoved, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get accountUid => $composableBuilder(
    column: $table.accountUid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryUid => $composableBuilder(
    column: $table.categoryUid,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get addAutomatically => $composableBuilder(
    column: $table.addAutomatically,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get lastAddedDate => $composableBuilder(
    column: $table.lastAddedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
          Reminder,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> created = const Value.absent(),
                Value<String> modified = const Value.absent(),
                Value<bool> isRemoved = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> accountUid = const Value.absent(),
                Value<String?> categoryUid = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> currencyCode = const Value.absent(),
                Value<String> period = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> time = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<bool> addAutomatically = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> lastAddedDate = const Value.absent(),
                Value<String> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                kind: kind,
                title: title,
                type: type,
                accountUid: accountUid,
                categoryUid: categoryUid,
                amount: amount,
                currencyCode: currencyCode,
                period: period,
                startDate: startDate,
                time: time,
                endDate: endDate,
                addAutomatically: addAutomatically,
                enabled: enabled,
                lastAddedDate: lastAddedDate,
                comment: comment,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String created,
                required String modified,
                Value<bool> isRemoved = const Value.absent(),
                required String kind,
                required String title,
                required String type,
                Value<String?> accountUid = const Value.absent(),
                Value<String?> categoryUid = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> currencyCode = const Value.absent(),
                required String period,
                required String startDate,
                required String time,
                Value<String?> endDate = const Value.absent(),
                required bool addAutomatically,
                Value<bool> enabled = const Value.absent(),
                Value<String?> lastAddedDate = const Value.absent(),
                Value<String> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                uid: uid,
                created: created,
                modified: modified,
                isRemoved: isRemoved,
                kind: kind,
                title: title,
                type: type,
                accountUid: accountUid,
                categoryUid: categoryUid,
                amount: amount,
                currencyCode: currencyCode,
                period: period,
                startDate: startDate,
                time: time,
                endDate: endDate,
                addAutomatically: addAutomatically,
                enabled: enabled,
                lastAddedDate: lastAddedDate,
                comment: comment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  BaseReferences<_$AppDatabase, $RemindersTable, Reminder>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
      Reminder,
      PrefetchHooks Function()
    >;
typedef $$CloudRowsTableCreateCompanionBuilder = CloudRowsCompanion Function({
  required String tableName_,
  required String uid,
  required String modified,
  Value<int> rowid,
});
typedef $$CloudRowsTableUpdateCompanionBuilder = CloudRowsCompanion Function({
  Value<String> tableName_,
  Value<String> uid,
  Value<String> modified,
  Value<int> rowid,
});

class $$CloudRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CloudRowsTable> {
  $$CloudRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tableName_ => $composableBuilder(
    column: $table.tableName_,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CloudRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CloudRowsTable> {
  $$CloudRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tableName_ => $composableBuilder(
    column: $table.tableName_,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CloudRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CloudRowsTable> {
  $$CloudRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tableName_ => $composableBuilder(
    column: $table.tableName_,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);
}

class $$CloudRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CloudRowsTable,
          CloudRow,
          $$CloudRowsTableFilterComposer,
          $$CloudRowsTableOrderingComposer,
          $$CloudRowsTableAnnotationComposer,
          $$CloudRowsTableCreateCompanionBuilder,
          $$CloudRowsTableUpdateCompanionBuilder,
          (CloudRow, BaseReferences<_$AppDatabase, $CloudRowsTable, CloudRow>),
          CloudRow,
          PrefetchHooks Function()
        > {
  $$CloudRowsTableTableManager(_$AppDatabase db, $CloudRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tableName_ = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String> modified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CloudRowsCompanion(
                tableName_: tableName_,
                uid: uid,
                modified: modified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tableName_,
                required String uid,
                required String modified,
                Value<int> rowid = const Value.absent(),
              }) => CloudRowsCompanion.insert(
                tableName_: tableName_,
                uid: uid,
                modified: modified,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CloudRowsTable, CloudRow>(table),
                  BaseReferences<_$AppDatabase, $CloudRowsTable, CloudRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CloudRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CloudRowsTable,
      CloudRow,
      $$CloudRowsTableFilterComposer,
      $$CloudRowsTableOrderingComposer,
      $$CloudRowsTableAnnotationComposer,
      $$CloudRowsTableCreateCompanionBuilder,
      $$CloudRowsTableUpdateCompanionBuilder,
      (CloudRow, BaseReferences<_$AppDatabase, $CloudRowsTable, CloudRow>),
      CloudRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TxnsTableTableManager get txns => $$TxnsTableTableManager(_db, _db.txns);
  $$TransfersTableTableManager get transfers =>
      $$TransfersTableTableManager(_db, _db.transfers);
  $$RatesTableTableManager get rates =>
      $$RatesTableTableManager(_db, _db.rates);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$CloudRowsTableTableManager get cloudRows =>
      $$CloudRowsTableTableManager(_db, _db.cloudRows);
}
