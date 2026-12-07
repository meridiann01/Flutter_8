import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';

// путь до файла, в котором будет сохраняться сгенерированный код
part 'gpu_database.g.dart';

// ===== Таблица Drift (ПР №8) =====
// таблица БД описывается как Dart-класс, унаследованный от Table:
// писать SQL на создание таблицы руками не нужно — его сгенерирует
// кодогенератор (drift_dev) в файл gpu_database.g.dart;
// каждая колонка — getter, возвращающий типизированный столбец
// (IntColumn/TextColumn), а скобки () в конце строки фиксируют тип
//
// @DataClassName('GpuItemRow') — чтобы избежать конфликта имён между
// моделью приложения FeatureItem и классом данных, который Drift
// генерирует сам, таблице задано имя класса строки GpuItemRow:
// так Drift сгенерирует класс GpuItemRow — представление одной записи
@DataClassName('GpuItemRow')
class GpuItems extends Table {
  // первичный ключ с автоувеличением — БД сама выдаёт 1, 2, 3 и дальше
  IntColumn get id => integer().autoIncrement()();

  // заголовок пункта каталога
  TextColumn get title => text()();

  // короткое описание пункта
  TextColumn get description => text()();

  // код иконки Material (целое число): сам объект IconData в БД
  // не сохранить, поэтому хранится код глифа, а в репозитории он
  // восстанавливается обратно в IconData(iconCode, 'MaterialIcons')
  IntColumn get iconCode => integer()();

  // путь к изображению пункта в папке assets — по заданию БД хранит
  // информацию о пунктах списка, включая путь к изображению
  TextColumn get imagePath => text()();
}

// ===== Конфигурация базы данных (ПР №8) =====
// @lazySingleton — аннотация injectable: в DI-контейнере GetIt класс
// зарегистрируется как ленивый синглтон — единственный экземпляр БД
// создаётся при первом обращении (getIt<AppDatabase>()) и живёт всё
// время работы приложения
//
// @DriftDatabase(tables: [GpuItems]) — аннотация Drift: список таблиц
// базы данных (их может быть несколько); из этого класса кодогенератор
// создаёт предка _$AppDatabase с готовыми методами запросов
@lazySingleton
@DriftDatabase(tables: [GpuItems])
final class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'gpu_catalog'));

  // driftDatabase(name: 'gpu_catalog') — из пакета drift_flutter:
  // открывает (а при отсутствии — создаёт и инициализирует) файл
  // базы SQLite в системной папке приложения, подбирая правильный
  // путь под каждую платформу (Android/iOS/десктоп/веб)

  // версия схемы БД: при изменении структуры таблиц версию нужно
  // увеличить — тогда Drift вызовет onUpgrade (миграция)
  @override
  int get schemaVersion => 1;

  // ===== Миграции =====
  // стратегия миграций (MigrationStrategy) описывает, что делать на
  // разных стадиях жизни БД:
  // onCreate — один раз, когда БД создаётся впервые;
  // onUpgrade — при каждом увеличении schemaVersion (тут пусто:
  // версия пока первая, структуру менять не приходилось);
  // beforeOpen — каждый раз при открытии БД
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          // создаём все таблицы (в нашем случае одну — GpuItems)
          await m.createAll();

          // первичное заполнение: то, что раньше лежало в файле
          // data/features_data.dart (список List<FeatureItem>), теперь
          // один раз кладётся в БД при первом запуске; batch выполняет
          // несколько SQL-операций за один проход (быстрее, чем вставлять
          // по одной)
          await batch((batch) {
            batch.insertAll(gpuItems, [
              GpuItemsCompanion.insert(
                title: 'Игры',
                description: 'Стабильные 60+ FPS в современных играх',
                iconCode: 0xea28, // иконка sports_esports
                imagePath: 'assets/images/gpu1.png',
              ),
              GpuItemsCompanion.insert(
                title: 'Нейросети',
                description: 'Локальный запуск ИИ-моделей на ядрах CUDA и Tensor',
                iconCode: 0xea4a, // иконка psychology
                imagePath: 'assets/images/gpu2.png',
              ),
              GpuItemsCompanion.insert(
                title: 'Видеомонтаж',
                description: 'Аппаратное ускорение кодека NVENC',
                iconCode: 0xe02c, // иконка movie
                imagePath: 'assets/images/gpu3.png',
              ),
              GpuItemsCompanion.insert(
                title: '3D-рендеринг',
                description: 'Быстрый рендер в Blender, Unreal Engine и 3ds Max',
                iconCode: 0xe9fe, // иконка view_in_ar
                imagePath: 'assets/images/gpu4.png',
              ),
              GpuItemsCompanion.insert(
                title: 'Трассировка лучей',
                description: 'Реалистичное освещение сцены в реальном времени',
                iconCode: 0xe518, // иконка light_mode
                imagePath: 'assets/images/gpu5.png',
              ),
            ]);
          });
        },
      );
}
