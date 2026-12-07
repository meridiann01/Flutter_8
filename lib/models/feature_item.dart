import 'package:flutter/material.dart';

// ===== Модель данных (доменная модель, ПР №8) =====
// модель — класс для описания данных приложения, которым пользуются
// все слои: блок, UI и слой данных; в ПР №8 модель приросла:
//   id        — идентификатор записи в таблице БД (первичный ключ);
//   imagePath — путь к изображению пункта (теперь хранится в БД,
//               а не в списке-константе внутри экрана)
// репозиторий собирает модель из строки БД (класс GpuItemRow,
// сгенерированный Drift) и передаёт её в блок и на экраны;
// все поля final — модель неизменяемая (immutable)
class FeatureItem {
  /// идентификатор записи в таблице БД
  final int id;

  /// заголовок пункта — крупный текст карточки
  final String title;

  /// короткое описание пункта — выводится мелким шрифтом в карточке
  final String description;

  /// иконка, которая отображается ПЕРЕД текстом;
  /// в БД хранится только код глифа (поле iconCode), а тут он
  /// восстанавливается обратно: IconData(iconCode, 'MaterialIcons')
  final IconData icon;

  /// путь к изображению пункта (файл из папки assets/images)
  final String imagePath;

  const FeatureItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.imagePath,
  });
}
