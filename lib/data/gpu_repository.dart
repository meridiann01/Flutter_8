import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../models/feature_item.dart';
import 'gpu_database.dart' as db;

// ===== Репозиторий (ПР №8) =====
// паттерн Repository — прослойка между бизнес-логикой (блоком) и
// конкретным хранилищем (БД Drift); блок и UI не знают, КАК хранятся
// данные — им видны только методы: getAllGpu(), getGpuById(),
// insertGpu(), updateGpu(), deleteGpu();
// если завтра вместо БД появится REST API — поменяется только этот
// файл, блок и экраны останутся как были
//
// @lazySingleton — репозиторий регистрируется в DI-контейнере GetIt
// как ленивый синглтон: экземпляр создаётся при первом запросе
// getIt<GpuRepository>() и живёт всё время работы приложения
@lazySingleton
class GpuRepository {
  // база данных Drift приходит в конструктор — внедрение зависимости
  // через DI (в di.config.dart: GpuRepository(gh<AppDatabase>())),
  // в UI-слое этот класс нигде не создаётся руками
  final db.AppDatabase _db;

  GpuRepository(this._db);

  // ===== CRUD-операции =====

  // read (R): получить все пункты каталога —
  // select(_db.gpuItems).get() это выборка всех строк таблицы
  Future<List<FeatureItem>> getAllGpu() async {
    final List<db.GpuItemRow> rows = await _db.select(_db.gpuItems).get();
    return rows.map(_rowToItem).toList();
  }

  // read (R): получить один пункт по идентификатору;
  // ..where((t) => t.id.equals(id)) — условие WHERE,
  // getSingle() вернёт один объект, а не список
  Future<FeatureItem> getGpuById(int id) async {
    final db.GpuItemRow row = await (_db.select(_db.gpuItems)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    return _rowToItem(row);
  }

  // create (C): добавить пункт — вставка через into().insert() с
  // моделью-помощником GpuItemsCompanion.insert (id БД сгенерирует
  // сама — autoIncrement)
  Future<int> insertGpu(FeatureItem item) {
    return _db.into(_db.gpuItems).insert(
          db.GpuItemsCompanion.insert(
            title: item.title,
            description: item.description,
            iconCode: item.icon.codePoint,
            imagePath: item.imagePath,
          ),
        );
  }

  // update (U): изменить пункт — update().write() с условием WHERE,
  // в Companion передаются только изменяемые поля
  Future<bool> updateGpu(FeatureItem item) {
    return (_db.update(_db.gpuItems)
          ..where((t) => t.id.equals(item.id)))
        .write(
          db.GpuItemsCompanion(
            title: Value(item.title),
            description: Value(item.description),
            iconCode: Value(item.icon.codePoint),
            imagePath: Value(item.imagePath),
          ),
        );
  }

  // delete (D): удалить пункт по идентификатору — delete().go()
  Future<int> deleteGpu(int id) {
    return (_db.delete(_db.gpuItems)..where((t) => t.id.equals(id))).go();
  }

  // ===== Преобразование данных =====
  // репозиторий превращает строку БД (GpuItemRow — класс, который
  // сгенерировал Drift) в модель приложения FeatureItem: наружу
  // отдаётся доменная модель, а внутренности хранения остаются внутри
  // слоя данных; код иконки (iconCode из БД) восстанавливается
  // обратно в IconData
  FeatureItem _rowToItem(db.GpuItemRow row) {
    return FeatureItem(
      id: row.id,
      title: row.title,
      description: row.description,
      icon: IconData(row.iconCode, fontFamily: 'MaterialIcons'),
      imagePath: row.imagePath,
    );
  }
}
