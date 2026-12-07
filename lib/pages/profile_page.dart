import 'package:flutter/material.dart';

import '../routes.dart';
import '../widgets/text_field.dart';

// вкладка «Профиль» основного экрана;
// в ПР №6 профиль — не отдельный экран, а вторая вкладка NavigationBar:
// он встраивается в IndexedStack основного экрана (без своего Scaffold
// и AppBar — их даёт основной экран); имя и email приходят через
// конструктор с данными маршрута /home
class ProfileView extends StatelessWidget {
  final String fullName;
  final String email;

  const ProfileView({super.key, this.fullName = "", required this.email});

  @override
  Widget build(BuildContext context) {
    // имя заполнено только после регистрации; при входе по email его нет
    final hasName = fullName.trim().isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // аватар
        Container(
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.only(top: 16, bottom: 16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorCard,
            border: Border.all(color: colorRed, width: 2),
          ),
          child: const Icon(Icons.person, size: 72, color: colorRed),
        ),

        // имя (если есть) и email
        if (hasName)
          Text(
            fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        const SizedBox(height: 8),
        Text(
          email,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: colorBlue),
        ),
        const SizedBox(height: 24),

        // выход — возврат на экран авторизации (с заменой маршрута)
        ElevatedButton(
          onPressed: () =>
              Navigator.pushReplacementNamed(context, Routes.login),
          style: ElevatedButton.styleFrom(
            backgroundColor: colorCard,
            foregroundColor: colorRed,
            side: const BorderSide(color: colorRed),
            minimumSize: const Size(double.infinity, 48),
          ),
          child: const Text("Выйти"),
        ),
      ],
    );
  }
}
