import 'package:diva_driver/core/cubit/base_state.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/result.dart';
import 'package:diva_driver/features/profile/data/repositories/profile_repository.dart';
import 'package:diva_driver/features/profile/presentation/bloc/language_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Saves the picked language on the server ("اللغة" screen). On success the
/// screen switches the app with `LocaleCubit` and goes back.
@injectable
class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit(this._profileRepository) : super(const LanguageState());

  final ProfileRepository _profileRepository;

  /// [languageCode] is the app's `ar` / `en`.
  Future<void> save(String languageCode) async {
    if (state.status == AppStatus.loading) return;
    emit(state.copyWith(status: AppStatus.loading, isOffline: false));
    final result = await _profileRepository.updateLanguage(languageCode);
    switch (result) {
      case Success():
        emit(
          state.copyWith(status: AppStatus.success, languageCode: languageCode),
        );
      case Error(:final exception):
        emit(
          state.copyWith(
            status: AppStatus.failure,
            isOffline: exception is NoInternetConnectionException,
            errorMessage: exception is ServerException
                ? exception.message
                : exception.toString(),
          ),
        );
    }
  }
}
