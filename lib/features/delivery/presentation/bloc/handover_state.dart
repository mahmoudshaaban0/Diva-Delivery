import 'package:diva_driver/core/cubit/base_state.dart';
import 'package:diva_driver/features/delivery/data/models/proof_photo_model.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:equatable/equatable.dart';

/// The pages of Flow 05 "التسليم والتحصيل", in order. The collection
/// pages ([method], [cash], [bank]) only show for unpaid cash-on-delivery
/// orders.
enum HandoverStep { method, cash, bank, proof, confirm, done }

/// A photo the courier took. It stays on the device until the handover
/// sends it (`/orders/delivered`, or the receipt with `/collect-payment`).
class ProofPhoto extends Equatable {
  const ProofPhoto({required this.kind, required this.path});

  final ProofPhotoKind kind;

  /// The file on the device.
  final String path;

  @override
  List<Object?> get props => [kind, path];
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
    this.isPaymentCollected = false,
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

  /// `/collect-payment` went through, so a retried handover skips it.
  final bool isPaymentCollected;

  /// Unpaid cash-on-delivery: the collection step comes first.
  bool get needsCollection => order?.needsCollection ?? false;

  bool get isBankTransfer =>
      needsCollection && method == PaymentMethod.bankTransfer;

  /// The proof photos for this customer type: the order and the house
  /// (individual), or the order, the storefront and the signed invoice
  /// (business).
  List<ProofPhotoKind> get proofKinds =>
      order?.customerType == CustomerType.business
      ? const [
          ProofPhotoKind.order,
          ProofPhotoKind.storefront,
          ProofPhotoKind.signedInvoice,
        ]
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

  /// Every photo of [kinds] is taken.
  bool hasPhotos(List<ProofPhotoKind> kinds) => kinds.every(photos.containsKey);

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
    bool? isPaymentCollected,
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
      isPaymentCollected: isPaymentCollected ?? this.isPaymentCollected,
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
    isPaymentCollected,
  ];
}
