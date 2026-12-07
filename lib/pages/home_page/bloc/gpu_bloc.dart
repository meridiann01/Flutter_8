import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';

import '../../../data/gpu_repository.dart';
import '../../../models/feature_item.dart';

part 'gpu_event.dart';
part 'gpu_state.dart';

// ===== BLoC (ПР №7) + внедрение зависимости (ПР №8) =====
// блок работает как «чёрный ящик»: на входе события (sinks),
// на выходе состояния (streams); UI отправляет событие -> блок
// обрабатывает его и выдаёт новое состояние -> UI перестраивается
//
// в ПР №8 блок получил зависимость — репозиторий: раньше список
// приходил из файла-константы features_data.dart, теперь блок вообще
// не знает, откуда данные — он дёргает метод репозитория getAllGpu(),
// а тот читает их из БД Drift
//
// @injectable — аннотация injectable: класс регистрируется в
// контейнере GetIt как factory — новый экземпляр блока рождается
// при каждом запросе getIt<GpuBloc>() (в main.dart), а репозиторий
// автоматически приезжает в конструктор
@injectable
class GpuBloc extends Bloc<GpuEvent, GpuState> {
  // репозиторий — источник данных для блока (поле final: подменяется
  // только при создании блока из DI-контейнера)
  final GpuRepository repository;

  // конструктор GpuBloc(this.repository): зависимость внедряется
  // сама — благодаря регистрации в di.config.dart;
  // super(const GpuInitial()) — начальное состояние: ничего не загружено;
  // on<LoadGpuEvent>(_onLoadGpu) — регистрация обработчика события
  GpuBloc(this.repository) : super(const GpuInitial()) {
    on<LoadGpuEvent>(_onLoadGpu);
  }

  // обработчик события — здесь живёт бизнес-логика;
  // параметр Emitter<GpuState> emit — через метод emit блок выдаёт новое
  // состояние в поток состояний, UI подписан на этот поток
  // (через BlocBuilder) и перестраивается
  Future<void> _onLoadGpu(
    LoadGpuEvent event,
    Emitter<GpuState> emit,
  ) async {
    // 1) меняем состояние на загрузку — UI покажет индикатор прогресса
    emit(const GpuLoading());
    try {
      // 2) запрос к слою данных: репозиторий читает пункты каталога из
      //    базы Drift и преобразует строки GpuItemRow в модель FeatureItem
      final items = await repository.getAllGpu();
      // 3) возвращаем новое состояние со списком пунктов из БД
      emit(GpuLoaded(items));
    } catch (e) {
      // при ошибке — состояние с сообщением для пользователя
      emit(
        const GpuError('Не удалось загрузить данные'),
      );
    }
  }
}
