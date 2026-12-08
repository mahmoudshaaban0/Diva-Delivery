import 'package:equatable/equatable.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// The pages of Flow 05 "التسليم والتحصيل", in order. The collection
/// pages ([method], [cash], [bank]) only show for unpaid cash-on-delivery
/// orders.
enum HandoverStep { method, cash, bank, proof, confirm, done }

enum ProofUploadStatus { uploading, uploaded, failed }

/// A photo the courier took, and how its upload is going.
class ProofPhoto extends Equatable {
  const ProofPhoto({
    required this.kind,
    required this.path,
    this.status = ProofUploadStatus.uploading,
    this.progress = 0,
    this.id = '',
  });

  final ProofPhotoKind kind;

  /// The file on the device (shown right away, before the upload ends).
  final String path;
  final ProofUploadStatus status;

  /// 0 to 1 while [status] is uploading.
  final double progress;

  /// The server's id once uploaded.
  final String id;

  ProofPhoto copyWith({
    ProofUploadStatus? status,
    double? progress,
    String? id,
  }) {
    return ProofPhoto(
      kind: kind,
      path: path,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      id: id ?? this.id,
    );
  }

  @override
  List<Object?> get props => [kind, path, status, progress, id];
}

/// Flow 05. [status] is loading the order (only when the screen was opened
/// without one); [submitStatus] is the final "اسحب لتأكيد التسليم".
class HandoverState extends BaseState<HandoverState> {
  const HandoverState({
    super.status,
    super.errorMessage,
    this.order,
    this.step = HandoverStep.method,
    this.method = PaymentMethod.cashOnDelivery,
    this.cashText = '',
    this.note = '',
    this.photos = const {},
    this.submitStatus = AppStatus.initial,
    this.isOffline = false,
    this.nextOrder,
  });

  final OrderModel? order;
  final HandoverStep step;

  /// How the courier says the customer paid (collection pages only).
  final PaymentMethod method;

  /// The cash amount as typed (Western digits).
  final String cashText;

  /// Optional note when the cash differs from the total.
  final String note;
  final Map<ProofPhotoKind, ProofPhoto> photos;
  final AppStatus submitStatus;

  /// The last failure was a missing connection.
  final bool isOffline;

  /// The courier's next current order, for the "طلبك التالي" card.
  final OrderModel? nextOrder;

  /// Unpaid cash-on-delivery: the collection step comes first.
  bool get needsCollection => order?.needsCollection ?? false;

  bool get isBankTransfer =>
      needsCollection && method == PaymentMethod.bankTransfer;

  /// The two proof photos for this customer type.
  List<ProofPhotoKind> get proofKinds =>
      order?.customerType == CustomerType.business
      ? const [ProofPhotoKind.storefront, ProofPhotoKind.signedInvoice]
      : const [ProofPhotoKind.order, ProofPhotoKind.house];

  /// Every photo the handover sends (with the receipt for a transfer).
  List<ProofPhotoKind> get requiredKinds => [
    if (isBankTransfer) ProofPhotoKind.transferReceipt,
    ...proofKinds,
  ];

  double? get cashAmount => double.tryParse(cashText);

  /// Cash typed minus the total (0 when it matches or nothing is typed).
  double get cashDifference {
    final amount = cashAmount;
    final total = order?.total ?? 0;
    if (amount == null) return 0;
    final difference = amount - total;
    return difference.abs() < 0.005 ? 0 : difference;
  }

  /// What the courier collected: the cash typed, or the total for a
  /// transfer. Null for prepaid orders.
  double? get collectedAmount => !needsCollection
      ? null
      : isBankTransfer
      ? order?.total
      : cashAmount;

  int get remainingPhotos =>
      proofKinds.where((kind) => !photos.containsKey(kind)).length;

  bool get hasFailedUploads =>
      photos.values.any((photo) => photo.status == ProofUploadStatus.failed);

  /// Every photo is taken and none is still uploading (failed ones are
  /// sent again before the handover).
  bool hasPhotos(List<ProofPhotoKind> kinds) => kinds.every((kind) {
    final photo = photos[kind];
    return photo != null && photo.status != ProofUploadStatus.uploading;
  });

  bool get isSubmitting => submitStatus == AppStatus.loading;

  /// 1-based position in the stepper (التحصيل · إثبات التسليم · التأكيد).
  int get stepNumber {
    final offset = needsCollection ? 1 : 0;
    return switch (step) {
      HandoverStep.method || HandoverStep.cash || HandoverStep.bank => 1,
      HandoverStep.proof => 1 + offset,
      HandoverStep.confirm || HandoverStep.done => 2 + offset,
    };
  }

  @override
  HandoverState copyWith({
    AppStatus? status,
    String? errorMessage,
    OrderModel? order,
    HandoverStep? step,
    PaymentMethod? method,
    String? cashText,
    String? note,
    Map<ProofPhotoKind, ProofPhoto>? photos,
    AppStatus? submitStatus,
    bool? isOffline,
    OrderModel? nextOrder,
  }) {
    return HandoverState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      order: order ?? this.order,
      step: step ?? this.step,
      method: method ?? this.method,
      cashText: cashText ?? this.cashText,
      note: note ?? this.note,
      photos: photos ?? this.photos,
      submitStatus: submitStatus ?? this.submitStatus,
      isOffline: isOffline ?? this.isOffline,
      nextOrder: nextOrder ?? this.nextOrder,
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    order,
    step,
    method,
    cashText,
    note,
    photos,
    submitStatus,
    isOffline,
    nextOrder,
  ];
}
