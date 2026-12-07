import 'package:flutter/material.dart';

import '../models/feature_item.dart';
import '../widgets/text_field.dart';
import 'home_page/home_page.dart';

// экран детализации пункта основного экрана;
// пункт (модель FeatureItem из lib/models) приходит сюда через
// arguments маршрута; в ПР №8 экран прирос показом изображения:
// путь к картинке хранится в БД Drift (поле imagePath
// таблицы GpuItems) и приезжает внутри модели FeatureItem;
// стрелка «назад» в AppBar появляется сама — в стеке есть основной
// экран (переход делали через Navigator.pushNamed)
class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    // достаём переданный пункт из параметров маршрута
    final FeatureItem item =
        ModalRoute.of(context)?.settings.arguments as FeatureItem;

    return Scaffold(
      backgroundColor: deepBlack,
      appBar: AppBar(
        backgroundColor: cardBlack,
        centerTitle: true,
        title: const Text(
          'ДЕТАЛИЗАЦИЯ',
          style: TextStyle(color: colorRed, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // иконка пункта
          Container(
            padding: const EdgeInsets.all(28),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorCard,
              border: Border.all(color: colorRed, width: 2),
            ),
            child: Icon(item.icon, size: 72, color: colorRed),
          ),

          // изображение пункта — путь к картинке хранится в БД Drift
          // (imagePath) и приезжает внутри модели FeatureItem;
          // контейнер повторяет стиль карточек ленты основного экрана
          Container(
            width: double.infinity,
            height: 180,
            padding: const EdgeInsets.all(6),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: cardBlack,
              border: Border.all(color: neonRed, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                item.imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // название пункта
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cardBlack,
              border: Border.all(color: neonRed, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: neonRed,
                letterSpacing: 1.5,
                fontFamily: 'RussoOne',
              ),
            ),
          ),
          const SizedBox(height: 16),

          // описание пункта
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBlack,
              border: Border.all(color: neonBlue, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.description,
              style: const TextStyle(
                fontSize: 15,
                color: textWhite,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
