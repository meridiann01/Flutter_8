// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:flutter_application_1/data/gpu_database.dart' as _i337;
import 'package:flutter_application_1/data/gpu_repository.dart' as _i967;
import 'package:flutter_application_1/pages/home_page/bloc/gpu_bloc.dart'
    as _i68;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    // класс AppDatabase помечен @lazySingleton в data/gpu_database.dart
    gh.lazySingleton<_i337.AppDatabase>(() => _i337.AppDatabase());
    // репозиторий GpuRepository помечен @lazySingleton, БД внедряется в конструктор
    gh.lazySingleton<_i967.GpuRepository>(
      () => _i967.GpuRepository(gh<_i337.AppDatabase>()),
    );
    // блок GpuBloc помечен @injectable — регистрируется как factory,
    // новый экземпляр рождается при каждом запросе getIt<GpuBloc>()
    gh.factory<_i68.GpuBloc>(
      () => _i68.GpuBloc(gh<_i967.GpuRepository>()),
    );
    return this;
  }
}
