import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_test/api/api.dart';
import 'package:movies_test/model/model.dart';

import 'tmdb_config_state.dart';

class TmdbConfigCubit extends Cubit<TmdbConfigState> {
  TmdbConfigCubit() : super(TmdbConfigInit());

  Future<void> onLoadConfiguration() async {
    if (state is TmdbConfigSuccess) return;
    emit(TmdbConfigLoading(configuration: state.configuration));

    try {
      final apiResponse = await MovieRepositories.getConfiguration()
          .timeout(const Duration(seconds: 3));
      if (apiResponse != null &&
          apiResponse.success &&
          apiResponse.data is Map<String, dynamic>) {
        final config = TmdbConfiguration.fromJson(
          apiResponse.data as Map<String, dynamic>,
        );
        TmdbImageHelper.instance.updateConfig(config);
        emit(TmdbConfigSuccess(configuration: config));
        return;
      }

      final fallback = TmdbConfiguration.fallback();
      TmdbImageHelper.instance.updateConfig(fallback);
      emit(TmdbConfigFallback(configuration: fallback));
    } catch (_) {
      final fallback = TmdbConfiguration.fallback();
      TmdbImageHelper.instance.updateConfig(fallback);
      emit(TmdbConfigFallback(configuration: fallback));
    }
  }
}
