// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND
// Part of gpu_database.dart.
// **************************************************************************
// DriftDatabaseGenerator
// **************************************************************************

// ignore_for_file: type=lint

part of 'gpu_database.dart';

@DataClassName('GpuItemRow')
class $GpuItemsTable extends GpuItems
    with TableInfo<$GpuItemsTable, GpuItemRow> {
  @override
  final String? alias;

  @override
  final String actualTableName = $GpuItemsTable._;

  static const _ = $GpuItemsTable();

  const $GpuItemsTable({this.alias}) : super();

  @override
  final Set<GeneratedColumn> $primaryKey = const {id};

  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        description,
        iconCode,
        imagePath,
      ];

  @override
  GeneratedColumn<int> get id => $GpuItemsTable._id;

  static const GeneratedColumn<int> _id = GeneratedColumn<int>(
      'id', const $GpuItemsTable(), true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsPrimaryKey(true, true, null));

  @override
  GeneratedColumn<String> get title => $GpuItemsTable._title;

  static const GeneratedColumn<String> _title = GeneratedColumn<String>(
      'title', const $GpuItemsTable(), true,
      type: DriftSqlType.string,
      requiredDuringInsert: true);

  @override
  GeneratedColumn<String> get description => $GpuItemsTable._description;

  static const GeneratedColumn<String> _description =
      GeneratedColumn<String>('description', const $GpuItemsTable(), true,
          type: DriftSqlType.string, requiredDuringInsert: true);

  @override
  GeneratedColumn<int> get iconCode => $GpuItemsTable._iconCode;

  static const GeneratedColumn<int> _iconCode = GeneratedColumn<int>(
      'icon_code', const $GpuItemsTable(), true,
      type: DriftSqlType.int,
      requiredDuringInsert: true);

  @override
  GeneratedColumn<String> get imagePath => $GpuItemsTable._imagePath;

  static const GeneratedColumn<String> _imagePath =
      GeneratedColumn<String>('image_path', const $GpuItemsTable(), true,
          type: DriftSqlType.string, requiredDuringInsert: true);

  @override
  GpuItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GpuItemRow(
      id: attachedDatabase.typeSystem
          .read<int>(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeSystem
          .read<String>(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeSystem.read<String>(
          DriftSqlType.string, data['${effectivePrefix}description'])!,
      iconCode: attachedDatabase.typeSystem
          .read<int>(DriftSqlType.int, data['${effectivePrefix}icon_code'])!,
      imagePath: attachedDatabase.typeSystem.read<String>(
          DriftSqlType.string, data['${effectivePrefix}image_path'])!,
    );
  }

  @override
  $GpuItemsTable createAlias(String alias) {
    return $GpuItemsTable(alias: alias);
  }
}

/// класс одной строки таблицы GpuItems (генерируется из описания
/// таблицы; имя задано аннотацией @DataClassName('GpuItemRow'))
class GpuItemRow extends DataClass implements Insertable<GpuItemRow> {
  final int id;
  final String title;
  final String description;
  final int iconCode;
  final String imagePath;
  const GpuItemRow({
    required this.id,
    required this.title,
    required this.description,
    required this.iconCode,
    required this.imagePath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['icon_code'] = Variable<int>(iconCode);
    map['image_path'] = Variable<String>(imagePath);
    return map;
  }

  GpuItemsCompanion toCompanion(bool nullToAbsent) {
    return GpuItemsCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      iconCode: Value(iconCode),
      imagePath: Value(imagePath),
    );
  }

  factory GpuItemRow.fromJson(Map<String, dynamic> json) {
    return GpuItemRow(
      id: const IntType().mapFromDatabaseResponse(json['id'])!,
      title: const StringType().mapFromDatabaseResponse(json['title'])!,
      description:
          const StringType().mapFromDatabaseResponse(json['description'])!,
      iconCode: const IntType().mapFromDatabaseResponse(json['icon_code'])!,
      imagePath:
          const StringType().mapFromDatabaseResponse(json['image_path'])!,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon_code': iconCode,
      'image_path': imagePath,
    };
  }

  static GpuItemsCompanion fromJsonCompanion(Map<String, dynamic> json) {
    return GpuItemsCompanion(
      id: Value(const IntType().mapFromDatabaseResponse(json['id'])!),
      title: Value(const StringType().mapFromDatabaseResponse(json['title'])!),
      description: Value(
          const StringType().mapFromDatabaseResponse(json['description'])!),
      iconCode:
          Value(const IntType().mapFromDatabaseResponse(json['icon_code'])!),
      imagePath: Value(
          const StringType().mapFromDatabaseResponse(json['image_path'])!),
    );
  }
}

/// модель-помощник для операций insert / update: позволяет указать
/// только необходимые параметры и работать с nullable-полями и
/// autoincrement-id, которые нельзя задать в обычной модели
class GpuItemsCompanion extends Insertable<GpuItemRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> description;
  final Value<int> iconCode;
  final Value<String> imagePath;
  const GpuItemsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.iconCode = const Value.absent(),
    this.imagePath = const Value.absent(),
  });

  /// создаёт объект для вставки новой строки в таблицу
  static GpuItemsCompanion insert({
    String? id,
    required String title,
    required String description,
    required int iconCode,
    required String imagePath,
  }) {
    return GpuItemsCompanion(
      id: id == null ? const Value.absent() : Value(id),
      title: Value(title),
      description: Value(description),
      iconCode: Value(iconCode),
      imagePath: Value(imagePath),
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconCode.present) {
      map['icon_code'] = Variable<int>(iconCode.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    return map;
  }

  @override
  GpuItemsCompanion copyWith({
    Value<int> id = const Value.absent(),
    Value<String> title = const Value.absent(),
    Value<String> description = const Value.absent(),
    Value<int> iconCode = const Value.absent(),
    Value<String> imagePath = const Value.absent(),
  }) {
    return GpuItemsCompanion(
      id: id.present ? id : this.id,
      title: title.present ? title : this.title,
      description: description.present ? description : this.description,
      iconCode: iconCode.present ? iconCode : this.iconCode,
      imagePath: imagePath.present ? imagePath : this.imagePath,
    );
  }
}

class _$AppDatabase extends $AppDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);

  @override
  $GpuItemsTable get gpuItems => $GpuItemsTable();

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [$GpuItemsTable()];
}

abstract class $AppDatabase extends GeneratedDatabase {
  $AppDatabase(QueryExecutor e) : super(e);
  $AppDatabase.connect(QueryExecutor e) : super.connect(e);

  $GpuItemsTable get gpuItems;

  @override
  Iterable<TableInfo> get allTables =>
      allSchemaEntities.whereType<TableInfo>();

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities;
}
