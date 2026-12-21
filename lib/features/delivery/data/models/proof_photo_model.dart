/// What a proof photo shows (Figma Flow 05). [toJson] is its key in the
/// `photos` of `/api/courier/orders/delivered`.
enum ProofPhotoKind {
  /// The order in hand at the door (both customer types).
  order,

  /// Individual customer: the front of the house with its number.
  house,

  /// Business customer: the shop front with its name.
  storefront,

  /// Business customer: the invoice signed by the receiver.
  signedInvoice,

  /// Bank transfer collection: the receipt on the customer's phone. Sent
  /// with `/api/courier/orders/collect-payment`, not with the photos.
  transferReceipt;

  String toJson() => switch (this) {
    ProofPhotoKind.order => 'shipment',
    ProofPhotoKind.house => 'residence',
    ProofPhotoKind.storefront => 'branch',
    ProofPhotoKind.signedInvoice => 'invoice',
    ProofPhotoKind.transferReceipt => 'receipt',
  };
}
