import 'package:bloc/bloc.dart';
import 'package:cute_cuppas/services/photo_library_service.dart';
import 'package:equatable/equatable.dart';

class SaveImageState extends Equatable {
  const SaveImageState({this.saving = false, this.success, this.error});

  final bool saving;
  final bool? success;
  final String? error;

  SaveImageState copyWith({bool? saving, bool? success, String? error}) {
    return SaveImageState(
      saving: saving ?? this.saving,
      success: success ?? this.success,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [saving, success, error];

  @override
  String toString() {
    return 'SaveImageState(saving: $saving, success: $success, error: $error)';
  }
}

class SaveImageCubit extends Cubit<SaveImageState> {
  SaveImageCubit({required this.service, required this.saveFailureMessage})
    : super(const SaveImageState());

  final PhotoLibraryService service;
  final String saveFailureMessage;

  Future<void> save(String url) async {
    emit(const SaveImageState(saving: true));
    final result = await service.saveImageFromUrl(url);
    if (result is SaveSuccess) {
      emit(state.copyWith(saving: false, success: true));
    } else {
      emit(
        state.copyWith(
          saving: false,
          success: false,
          error: (result is SaveFailure) ? result.message : saveFailureMessage,
        ),
      );
    }
  }
}
