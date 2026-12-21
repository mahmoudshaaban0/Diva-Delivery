import 'package:diva_driver/core/constants/app_constants.dart';
import 'package:equatable/equatable.dart';

/// A reason a delivery couldn't be completed ("تعذّر التسليم"), from
/// `/api/courier/orders/reasons` (`result.reasons[]`):
/// `{"id": 1, "name": "Phone off"}`.
class FailureReasonModel extends Equatable {
  const FailureReasonModel({
    required this.id,
    required this.name,
    this.isRefusal = false,
  });

  /// [isRefusal] comes from the reason's type (`type` or `reason_type`:
  /// `refused` / `no_answer`) once the server sends it, otherwise from
  /// [AppConstants.refusedReasonIds].
  FailureReasonModel.fromJson(Map<String, dynamic> json)
    : id = (json['id'] as num?)?.toInt() ?? 0,
      name = json['name'] as String? ?? '',
      isRefusal = (json['type'] ?? json['reason_type']) is String
          ? (json['type'] ?? json['reason_type']) == 'refused'
          : AppConstants.refusedReasonIds.contains(
              (json['id'] as num?)?.toInt(),
            );

  final int id;

  /// Display text, as the server sends it.
  final String name;

  /// The customer refused the order (`/orders/refused`); otherwise they
  /// couldn't be reached (`/orders/no-answer`).
  final bool isRefusal;

  @override
  List<Object?> get props => [id, name, isRefusal];
}
