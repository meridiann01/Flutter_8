part of 'gpu_bloc.dart';

// ===== Состояния BLoC (практическая работа №7) =====
// состояние (State) — данные, которые влияют на то, как выглядит
// интерфейс в данный момент; в ответ на события блок выдаёт новое
// состояние, а UI перестраивается под него (виджет BlocBuilder);
// по заданию реализованы 4 состояния: initial, loading, loaded, error

/// @immutable и sealed — смысл тот же, что и у событий:
/// состояния неизменяемы, а компилятор проверяет полноту обработки
/// всех состояний в switch (см. home_page.dart)
@immutable
sealed class GpuState {
  const GpuState();
}

/// initial — ничего не загружено (экран пустой)
final class GpuInitial extends GpuState {
  const GpuInitial();
}

/// loading — идёт загрузка (индикатор прогресса)
final class GpuLoading extends GpuState {
  const GpuLoading();
}

/// loaded — успешная загрузка: получен список пунктов каталога
final class GpuLoaded extends GpuState {
  final List<FeatureItem> features;

  const GpuLoaded(this.features);
}

/// error — ошибка при загрузке
final class GpuError extends GpuState {
  final String message;

  const GpuError(this.message);
}
