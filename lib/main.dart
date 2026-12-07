import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'di/di.dart';
import 'pages/detail_page.dart';
import 'pages/home_page/bloc/gpu_bloc.dart';
import 'pages/home_page/home_page.dart';
import 'pages/loading_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'routes.dart';

// вся новизна ПР №8 тут: перед запуском приложения все зависимости
// (база Drift, репозиторий, блок) разом регистрируются в сервис-
// локаторе get_it — setupDI() дёргает getIt.init() из
// сгенерированного di.config.dart
void main() {
  setupDI();
  runApp(const MyApp());
}

// практическая работа №8: приложение подключено к слою данных —
// локальная БД Drift, репозиторий и DI-контейнер (GetIt + Injectable);
// заставка, авторизация, регистрация и профиль — из ПР №6, блок и
// состояния — из ПР №7, снаружи всё выглядит как раньше
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Видеокарты',
      // стартовый маршрут — экран заставки
      initialRoute: Routes.loading,
      // таблица именованных маршрутов (императивная навигация)
      routes: {
        Routes.loading: (context) => const LoadingPage(),
        Routes.login: (context) => const LoginPage(),
        Routes.register: (context) => const RegisterPage(),

        // ===== DI + BLoC (ПР №8) =====
        // блок больше не создаётся руками (GpuBloc()) — он достаётся из
        // контейнера GetIt: getIt<GpuBloc>(); GpuBloc помечен аннотацией
        // @injectable, поэтому в di.config.dart он зарегистрирован как
        // factory: при каждом открытии /home рождается новый экземпляр
        // блока, а репозиторий приезжает ему в конструктор сам
        // (GpuBloc(getIt<GpuRepository>())) — по заданию в UI-слое нет
        // ни одного ручного создания БД, репозитория или блока
        //
        // каскадный оператор (..) сразу отправляет событие загрузки —
        // данные начинают читаться из БД при открытии экрана
        Routes.home: (context) => BlocProvider(
              create: (_) => getIt<GpuBloc>()..add(const LoadGpuEvent()),
              child: const GpuPage(),
            ),
        Routes.detail: (context) => const DetailPage(),
      },
    );
  }
}
