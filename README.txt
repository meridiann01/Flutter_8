ПРАКТИЧЕСКАЯ РАБОТА №8 — Слой данных: Drift, Repository, DI (GetIt)
Гайд: что где создавать и заменять
(вариант с красно-синей палитрой и шрифтом RussoOne, как в ПР №3–№7)
=====================================================

ЧТО ДЕЛАЕТ ПРИЛОЖЕНИЕ
---------------------
Приложение ПР №7 (заставка -> авторизация -> основной экран с
NavigationBar -> детализация, состояние — BLoC) дополнено полноценным
слоем данных:
  1) моковые данные (файл data/features_data.dart, список List)
     ЗАМЕНЕНЫ локальной SQLite-базой на библиотеке Drift;
  2) добавлен паттерн Repository (GpuRepository) с CRUD-операциями;
  3) настроен DI-контейнер GetIt + Injectable: БД, репозиторий и
     блок регистрируются автоматически, вручную в UI-слое ничего
     не создается (задание).
Экраны и виджеты не перерисованы — данные теперь читаются из БД.

ШАГ 1. Открой свой проект Flutter (тот же, что в ПР №7).

ШАГ 2. В файле pubspec.yaml добавь зависимости и выполни:
       flutter pub get
         dependencies:
           drift: ^2.35.0
           drift_flutter: ^0.3.1
           path_provider: ^2.1.6
           get_it: ^9.3.0
           injectable: ^3.0.0
       dev_dependencies:
           drift_dev: ^2.35.0
           injectable_generator: ^3.1.3
           build_runner: ^2.16.1
       (flutter_bloc уже стоял с ПР №7; шрифт и картинки assets/
       images/gpu1.png ... gpu5.png уже подключены в ПР №3/№4.)

ШАГ 3. Создай НОВЫЕ папки и файлы в lib:
         - data/gpu_database.dart     (код №1 — таблица Drift +
                                       конфигурация БД + миграция и
                                       первичное заполнение)
         - data/gpu_repository.dart   (код №2 — репозиторий с CRUD)
         - di/di.dart                 (код №3 — DI-контейнер GetIt)

ШАГ 4. Запусти кодогенерацию (В ДВА ФАЙЛА):
       dart run build_runner build --delete-conflicting-outputs
       Появятся сгенерированные файлы:
         - data/gpu_database.g.dart   (классы GpuItemRow и запросы)
         - di/di.config.dart          (регистрации зависимостей в GetIt)
       (в архиве оба файла уже есть — команда нужна, если поменяешь
       таблицу или добавишь аннотации.)

ШАГ 5. Измени существующие файлы:
         - models/feature_item.dart — замени (код №4: добавились
           поля id и imagePath)
         - pages/home_page/bloc/gpu_bloc.dart — замени (код №5:
           блок получает репозиторий через конструктор, аннотация
           @injectable)
         - main.dart — замени (код №6: setupDI() и getIt<GpuBloc>())
         - pages/home_page/home_page.dart — убери список _images и
           сделай ImageCarousel(images: features.map((f) => f.imagePath)
           .toList()) (код №7 — фрагмент)
         - pages/detail_page.dart — добавь карточку с изображением
           Image.asset(item.imagePath) (код №8 — фрагмент)
         - файл data/features_data.dart УДАЛИ — данные теперь в БД.

Файлы login_page.dart, register_page.dart, profile_page.dart,
loading_page.dart, routes.dart и widgets/text_field.dart —
БЕЗ ИЗМЕНЕНИЙ из ПР №6/№7. События и состояния блока
(gpu_event.dart, gpu_state.dart) — БЕЗ ИЗМЕНЕНИЙ из ПР №7.

Итоговая структура lib:
  проект/                      <-- здесь pubspec.yaml
  └── lib/
      ├── main.dart                 (setupDI() + маршруты)
      ├── routes.dart               (имена маршрутов)
      ├── data/
      │   ├── gpu_database.dart     (таблица + БД + миграция)
      │   ├── gpu_database.g.dart   (СГЕНЕРИРОВАН drift_dev)
      │   └── gpu_repository.dart   (Repository, CRUD)
      ├── di/
      │   ├── di.dart               (getIt + setupDI())
      │   └── di.config.dart        (СГЕНЕРИРОВАН injectable)
      ├── models/
      │   └── feature_item.dart     (модель: + id, + imagePath)
      ├── pages/
      │   ├── loading_page.dart     (заставка, 4 секунды)
      │   ├── login_page.dart       (авторизация)
      │   ├── register_page.dart    (регистрация)
      │   ├── detail_page.dart      (детализация + картинка из БД)
      │   ├── profile_page.dart     (вкладка профиля)
      │   └── home_page/
      │       ├── home_page.dart    (основной экран + BlocBuilder)
      │       └── bloc/
      │           ├── gpu_bloc.dart    (блок + репозиторий)
      │           ├── gpu_event.dart   (события)
      │           └── gpu_state.dart   (состояния)
      └── widgets/
          └── text_field.dart        (кастомное поле ввода)

ЗАПУСК
------
ПКМ по lib/main.dart -> Run 'main.dart'. При первом запуске БД
создается и заполняется пятью пунктами автоматически (onCreate).

КАК РАБОТАЕТ СЛОЙ ДАННЫХ (о чём спрашивают)
-------------------------------------------
1. main() вызывает setupDI(): функция init() из СГЕНЕРИРОВАННОГО
   di.config.dart находит все классы с аннотациями и регистрирует
   их в GetIt:
     AppDatabase   -> @lazySingleton (один экземпляр на всё приложение)
     GpuRepository -> @lazySingleton (в конструктор приходит БД)
     GpuBloc       -> @injectable (factory: новый экземпляр при каждом
                      запросе, в конструктор приходит репозиторий)
2. При открытии /home BlocProvider берет блок из контейнера:
   getIt<GpuBloc>()..add(const LoadGpuEvent()) — вручную блок
   не создается (задание).
3. Блок: emit(GpuLoading) -> await repository.getAllGpu() ->
   emit(GpuLoaded(items)).
4. Репозиторий: select(_db.gpuItems).get() читает строки таблицы,
   затем _rowToItem() преобразует строку БД (GpuItemRow) в модель
   приложения FeatureItem — UI не знает про внутренности БД.
5. БД: таблица GpuItems описана на Dart (id, title, description,
   iconCode, imagePath). При первом запуске Drift создает файл
   gpu_catalog.db и выполняет onCreate: createAll() + batch.insertAll
   (первичное заполнение пятью пунктами).
6. Иконка в БД хранится как код глифа (iconCode — целое число):
   IconData сохранить в БД нельзя; в репозитории код восстанавливается:
   IconData(row.iconCode, fontFamily: 'MaterialIcons').

Жизненные циклы зависимостей (вопрос преподавателя):
- Singleton/LazySingleton — один экземпляр на всё приложение
  (БД, репозиторий; lazy — создается при первом обращении);
- Factory — новый экземпляр на каждый запрос (блок — новый
  при каждом открытии экрана /home);
- AsyncSingleton — для асинхронной инициализации (здесь не нужен:
  файл БД открывается лениво через drift_flutter).

Ключевые моменты (о чём спрашивают):
- part 'gpu_database.g.dart' — файл сгенерирован drift_dev командой
  dart run build_runner build; руками его не правят.
- @DataClassName('GpuItemRow') — имя класса строки таблицы, чтобы
  не конфликтовать с моделью FeatureItem.
- GpuItemsCompanion.insert — модель-помощник для insert/update:
  позволяет не указывать id (autoIncrement) и пропускать поля.
- MigrationStrategy: onCreate (создание + заполнение при первом
  запуске), onUpgrade (миграция при увеличении schemaVersion),
  beforeOpen (каждое открытие БД).
- Repository — прослойка между бизнес-логикой и хранилищем;
  CRUD: Create(insertGpu), Read(getAllGpu/getGpuById),
  Update(updateGpu), Delete(deleteGpu).
- GetIt — сервис-локатор (DI-контейнер), O(1) доступ без
  BuildContext; Injectable — кодогенератор поверх GetIt.
- Регистрация getIt<T>() вместо ручного new — реализацию можно
  подменить (мок для тестов) без изменения UI.

СКРИНШОТЫ ДЛЯ ОТЧЁТА
--------------------
1. Панель Project: структура lib (data/, di/, models/, pages/).
2. Основной экран (HomePage) после интеграции с Drift.
3. Экран детализации (DetailPage) — с картинкой из БД.
