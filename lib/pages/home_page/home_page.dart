import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/feature_item.dart';
import '../../routes.dart';
import '../profile_page.dart';
import 'bloc/gpu_bloc.dart';

// ===== Основной экран приложения (ПР №8) =====
// код экрана из ПР №7 дополнен интеграцией со слоем данных:
//   1) список пунктов приходит из состояния блока, а блок читает
//      его из БД Drift через репозиторий (паттерн Repository);
//   2) блок больше не создаётся руками — его достаёт main.dart из
//      контейнера GetIt (getIt<GpuBloc>());
//   3) пути к изображениям ленты теперь хранятся в БД (поле
//      imagePath) и приезжают вместе с пунктами каталога;
// панель NavigationBar, адаптивный дизайн и переход на экран
// детализации — без изменений из ПР №6

// ===== Палитра (как в ПР №4) =====
const Color deepBlack = Color(0xFF000000); // фон экрана
const Color cardBlack = Color(0xFF111827); // фон карточек
const Color neonRed = Color(0xFFFF1744); // акцентный красный
const Color neonBlue = Color(0xFF00B0FF); // акцентный синий
const Color textWhite = Color(0xFFE5E7EB); // основной текст

// список-константа _images из ПР №4 удалён: пути к изображениям
// теперь лежат в БД Drift (поле imagePath таблицы GpuItems)
// и приезжают на экран вместе с пунктами каталога из состояния блока

// основной экран приложения (в задании — страница HomePage);
// это StatefulWidget — он хранит номер выбранной вкладки нижней
// панели NavigationBar, а состоянием КАТАЛОГА управляет сам блок
// (GpuBloc): бизнес-логика вынесена из UI (паттерн BLoC)
class GpuPage extends StatefulWidget {
  const GpuPage({super.key});

  @override
  State<GpuPage> createState() => _GpuPageState();
}

class _GpuPageState extends State<GpuPage> {
  int _selectedIndex = 0; // активная вкладка NavigationBar

  @override
  Widget build(BuildContext context) {
    // данные пользователя, переданные с экрана авторизации через arguments
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    final String fullName =
        args is Map ? (args['fullName'] ?? '') as String : '';
    final String email = args is Map ? (args['email'] ?? '') as String : '';

    return Scaffold(
      backgroundColor: deepBlack,
      appBar: AppBar(
        // заголовок меняется вместе с выбранной вкладкой
        title: Text(
          _selectedIndex == 0 ? 'ВИДЕОКАРТЫ' : 'ПРОФИЛЬ',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: neonRed,
            letterSpacing: 2,
            fontFamily: 'RussoOne',
          ),
        ),
        centerTitle: true,
        backgroundColor: cardBlack,
        elevation: 0,
      ),
      // стек IndexedStack: обе вкладки уже построены, при переключении
      // через NavigationBar их состояние не теряется
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildCatalog(context), // вкладка «Главная»
          ProfileView(fullName: fullName, email: email), // вкладка «Профиль»
        ],
      ),
      // нижняя панель навигации (Material 3)
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardBlack,
        indicatorColor: neonRed.withOpacity(0.3),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.memory_outlined),
            selectedIcon: Icon(Icons.memory),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }

  // ===== Вкладка «Главная»: каталог под управлением BLoC =====
  Widget _buildCatalog(BuildContext context) {
    // виджет BlocBuilder (ПР №7) перестраивает UI при каждой смене
    // состояния GpuBloc — аналог StreamBuilder, но с API, заточенным
    // под BLoC; внутри — switch по sealed-классу GpuState: компилятор
    // проверяет полноту обработки, то есть что перехвачены ВСЕ состояния
    // (initial, loading, error, loaded); блок ищется в дереве виджетов
    // выше — его туда положил BlocProvider в main.dart
    return BlocBuilder<GpuBloc, GpuState>(
      builder: (context, state) {
        switch (state) {
          // initial — блок создан, загрузка ещё не начиналась
          case GpuInitial():
            return const Center(
              child: Text(
                'Данные ещё не загружены',
                style: TextStyle(color: textWhite),
              ),
            );

          // loading — идёт загрузка: показываем индикатор
          case GpuLoading():
            return const Center(
              child: CircularProgressIndicator(color: neonRed),
            );

          // error — ошибка загрузки: показываем сообщение
          case GpuError(:final message):
            return Center(
              child: Text(
                message,
                style: const TextStyle(color: textWhite),
              ),
            );

          // loaded — данные получены: показываем каталог;
          // (:final features) — паттерн-деконструкция: сразу достаём
          // список пунктов из объекта состояния
          case GpuLoaded(:final features):
            return _buildCatalogList(context, features);
        }
      },
    );
  }

  // каталог в состоянии GpuLoaded (код ПР №4 + адаптив из ПР №6):
  // список пунктов приходит из состояния блока, а не из локальной
  // константы, как было в прошлой работе
  Widget _buildCatalogList(BuildContext context, List<FeatureItem> features) {
    // адаптив 1: ширина экрана больше 600 — карточки пунктов в 2 столбца
    final bool isWide = MediaQuery.sizeOf(context).width > 600;

    // адаптив 2: десктоп или веб — увеличенные вертикальные отступы
    final bool isDesktop = kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
    final double verticalGap = isDesktop ? 50 : 16;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ===== Название видеокарты (без изменений из ПР №4) =====
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cardBlack,
            border: Border.all(color: neonRed, width: 2),
            boxShadow: [
              BoxShadow(
                color: neonRed.withOpacity(0.3),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'NVIDIA GeForce RTX 4070',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: neonRed,
              letterSpacing: 1.5,
              fontFamily: 'RussoOne',
            ),
          ),
        ),

        SizedBox(height: verticalGap),

        // ===== Описание (без изменений из ПР №4) =====
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBlack,
            border: Border.all(color: neonBlue, width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Графический процессор — это ключевой компонент компьютера, '
            'отвечающий за преобразование цифровых данных в визуальное '
            'изображение на экране и выполнение параллельных вычислений. '
            'Модель GeForce RTX 4070 базируется на архитектуре Ada Lovelace, '
            'поддерживает аппаратную трассировку лучей в реальном времени '
            'и функцию DLSS 3.',
            style: TextStyle(fontSize: 15, color: textWhite, height: 1.5),
            textAlign: TextAlign.justify,
          ),
        ),

        SizedBox(height: verticalGap),

        // горизонтальная лента изображений: пути к картинкам — из
        // состояния блока (imagePath каждого пункта, БД Drift);
        // map((f) => f.imagePath) превращает список пунктов в
        // список путей к изображениям
        ImageCarousel(images: features.map((f) => f.imagePath).toList()),

        SizedBox(height: verticalGap),

        // ===== Карточки пунктов: АДАПТИВ =====
        // широкий экран — сетка GridView в 2 столбца,
        // узкий — обычный вертикальный список (как в ПР №4);
        // пункты берём из состояния блока (features)
        if (isWide)
          GridView.builder(
            shrinkWrap: true, // высота сетки — по её содержимому
            physics: const NeverScrollableScrollPhysics(),
            itemCount: features.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // два столбца на широком экране
              mainAxisSpacing: 12, // вертикальные отступы между карточками
              crossAxisSpacing: 12,
              childAspectRatio: 3, // пропорции карточки (ширина / высота)
            ),
            itemBuilder: (context, index) =>
                _buildFeatureCard(context, features[index]),
          )
        else
          ListView.builder(
            shrinkWrap: true, // высота списка — по его содержимому
            physics: const NeverScrollableScrollPhysics(),
            itemCount: features.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildFeatureCard(context, features[index]),
            ),
          ),

        const SizedBox(height: 8),
        Divider(color: neonRed.withOpacity(0.5), thickness: 1),
        const SizedBox(height: 8),

        // ===== ФИО и группа (без изменений из ПР №4) =====
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cardBlack,
                border: Border.all(color: neonRed, width: 1.5),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: neonRed.withOpacity(0.2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(Icons.person, size: 32, color: neonRed),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cardBlack,
                  border: Border.all(color: neonBlue, width: 1.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Кочкин Наиль Денисович ИКБО-66-23',
                  style: TextStyle(fontSize: 15, color: textWhite),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // карточка одного пункта (Card + ListTile из ПР №4);
  // по нажатию — переход на экран детализации по именованному
  // маршруту, пункт передаётся через arguments
  Widget _buildFeatureCard(BuildContext context, FeatureItem item) {
    return Card(
      color: cardBlack,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: neonBlue, width: 1.5),
      ),
      child: ListTile(
        leading: Icon(item.icon, color: neonRed, size: 32), // иконка слева
        title: Text(
          item.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textWhite,
          ),
        ),
        subtitle: Text(
          item.description,
          style: const TextStyle(fontSize: 13, color: textWhite),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: neonBlue,
          size: 18,
        ),
        // переход на экран детализации: пункт передаётся через arguments
        onTap: () =>
            Navigator.pushNamed(context, Routes.detail, arguments: item),
      ),
    );
  }
}

/// горизонтальный список изображений (виджет из ПР №4);
/// в ПР №8 пути к картинкам приходят извне — из состояния блока
/// (в БД они лежат в поле imagePath таблицы GpuItems);
/// это StatefulWidget — хранит ScrollController, чтобы лента
/// реагировала на колёсико мыши и имела видимую полосу прокрутки
class ImageCarousel extends StatefulWidget {
  final List<String> images; // пути к изображениям из БД

  const ImageCarousel({super.key, required this.images});

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // перехватываем колёсико мыши и крутим список по горизонтали
    return Listener(
      onPointerSignal: (event) {
        if (event is PointerScrollEvent && _controller.hasClients) {
          final target = (_controller.offset + event.scrollDelta.dy)
              .clamp(0.0, _controller.position.maxScrollExtent);
          _controller.animateTo(
            target,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      },
      // видимая полоса прокрутки под лентой
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: SizedBox(
          height: 180,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  width: 260,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: cardBlack,
                    border: Border.all(color: neonRed, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      images[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
