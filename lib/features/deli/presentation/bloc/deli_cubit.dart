import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/result.dart';
import 'package:limitless_code_template/features/deli/data/repositories/deli_repository.dart';
import 'package:limitless_code_template/features/deli/presentation/bloc/deli_state.dart';

/// Rules: emit only through `state.copyWith(...)`, map errors inline in the
/// `switch` on `Result`, no private helpers.
@injectable
class DeliCubit extends Cubit<DeliState> {
  DeliCubit(this._deliRepository) : super(const DeliState());

  final DeliRepository _deliRepository;

  Future<void> getDeli() async {
    emit(state.copyWith(status: AppStatus.loading, isOffline: false));
    final result = await _deliRepository.getDeli();
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(status: AppStatus.success, deli: data));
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
