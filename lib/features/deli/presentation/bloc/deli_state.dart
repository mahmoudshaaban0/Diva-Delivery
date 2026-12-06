import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/features/deli/data/models/deli_response_model.dart';

class DeliState extends BaseState<DeliState> {
  const DeliState({
    super.status,
    super.errorMessage,
    this.deli,
    this.isOffline = false,
  });

  /// Null until loaded.
  final DeliResponseModel? deli;

  /// The last failure was a missing connection.
  final bool isOffline;

  @override
  DeliState copyWith({
    AppStatus? status,
    String? errorMessage,
    DeliResponseModel? deli,
    bool? isOffline,
  }) {
    return DeliState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      deli: deli ?? this.deli,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [...super.props, deli, isOffline];
}
