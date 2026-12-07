import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'di.config.dart';

// ===== DI-контейнер (ПР №8) =====
// get_it — типобезопасный сервис-локатор: даёт доступ к объектам из
// любой точки приложения без BuildContext и за константное время O(1)
final getIt = GetIt.instance;

// @InjectableInit() — аннотация injectable: кодогенератор
// (injectable_generator) сгенерирует в di.config.dart функцию init(),
// которая найдёт все классы с аннотациями (@lazySingleton,
// @injectable) и зарегистрирует их в GetIt
//
// setupDI() вызывается ОДИН раз из main() до runApp();
// файл di.config.dart руками не правят — он генерируется командой
// dart run build_runner build
@InjectableInit()
void setupDI() => getIt.init();
