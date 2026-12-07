import 'package:flutter/material.dart';

import '../routes.dart';
import '../widgets/text_field.dart';

// экран заставки;
// через 4 секунды — автоматический переход на экран авторизации
// с ЗАМЕНОЙ маршрута (pushReplacementNamed): назад с заставки
// вернуться нельзя
class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  @override
  void initState() {
    super.initState();

    // имитация инициализации (загрузка настроек, данных)
    Future.delayed(const Duration(seconds: 4), () {
      // mounted — проверяем, что экран ещё открыт
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, Routes.login);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.memory, size: 96, color: colorBlue),
            SizedBox(height: 24),
            Text(
              'ВИДЕОКАРТЫ',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: colorRed,
                letterSpacing: 2,
                fontFamily: 'RussoOne',
              ),
            ),
            SizedBox(height: 32),
            CircularProgressIndicator(color: colorRed),
          ],
        ),
      ),
    );
  }
}
