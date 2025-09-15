import 'package:bloc/bloc.dart';
import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:equatable/equatable.dart';

class CoffeeState extends Equatable {
  const CoffeeState({this.url, this.error, this.loading = false});

  final String? url;
  final String? error;
  final bool loading;

  CoffeeState copyWith({String? url, String? error, bool? loading}) {
    return CoffeeState(
      url: url ?? this.url,
      error: error ?? this.error,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [url, error, loading];

  @override
  String toString() =>
      'CoffeeState(url: $url, error: $error, loading: $loading)';
}

class CoffeeCubit extends Cubit<CoffeeState> {
  CoffeeCubit({required this.client, required this.loadFailureMessage})
    : super(const CoffeeState(loading: true)) {
    load();
  }

  final CoffeeApiClient client;
  final String loadFailureMessage;

  Future<void> load() async {
    emit(const CoffeeState(loading: true));
    try {
      final url = await client.getRandomImageUrl();
      emit(state.copyWith(url: url, loading: false));
    } on Exception catch (_) {
      emit(state.copyWith(error: loadFailureMessage, loading: false));
    }
  }
}
