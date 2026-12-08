/// What a proof-of-delivery photo shows (Figma Flow 05).
enum ProofPhotoKind {
  /// Individual customer: the order in hand at the door.
  order,

  /// Individual customer: the front of the house with its number.
  house,

  /// Business customer: the shop front with its name.
  storefront,

  /// Business customer: the invoice signed by the receiver.
  signedInvoice,

  /// Bank transfer collection: the receipt on the customer's phone.
  transferReceipt;

  String toJson() => switch (this) {
    ProofPhotoKind.order => 'order',
    ProofPhotoKind.house => 'house',
    ProofPhotoKind.storefront => 'storefront',
    ProofPhotoKind.signedInvoice => 'signed_invoice',
    ProofPhotoKind.transferReceipt => 'transfer_receipt',
  };
}

/// One uploaded proof photo.
///
/// NOTE: assumed payload until the API contract is shared:
/// `{"result": {"success": true, "photo_id": 41}}`.
class ProofPhotoModel {
  const ProofPhotoModel({required this.id});

  ProofPhotoModel.fromJson(Map<String, dynamic> json)
    : id = '${json['photo_id'] ?? json['id'] ?? ''}';

  /// The server's id for the photo, sent again with the handover.
  final String id;
}
