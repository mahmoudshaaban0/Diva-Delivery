import 'package:limitless_code_template/core/cubit/base_state.dart';

class LanguageState extends BaseState<LanguageState> {
  const LanguageState({
    super.status,
    super.errorMessage,
    this.languageCode,
    this.isOffline = false,
  });

  /// The language that was saved on the server (set on success), for the
  /// screen to apply with `LocaleCubit`.
  final String? languageCode;

  /// The last failure was a missing connection (shown as a toast).
  final bool isOffline;

  @override
  LanguageState copyWith({
    AppStatus? status,
    String? errorMessage,
    String? languageCode,
    bool? isOffline,
  }) {
    return LanguageState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      languageCode: languageCode ?? this.languageCode,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [...super.props, languageCode, isOffline];
}
