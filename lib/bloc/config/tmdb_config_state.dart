import 'package:movies_test/model/model.dart';

abstract class TmdbConfigState {
  final TmdbConfiguration configuration;

  const TmdbConfigState({required this.configuration});
}

class TmdbConfigInit extends TmdbConfigState {
  TmdbConfigInit() : super(configuration: TmdbConfiguration.fallback());
}

class TmdbConfigLoading extends TmdbConfigState {
  const TmdbConfigLoading({required super.configuration});
}

class TmdbConfigSuccess extends TmdbConfigState {
  const TmdbConfigSuccess({required super.configuration});
}

class TmdbConfigFallback extends TmdbConfigState {
  const TmdbConfigFallback({required super.configuration});
}
