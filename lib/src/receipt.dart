/// Thermal paper width used for on-screen preview.
enum ReceiptPaperSize {
  /// ~58mm roll, common on portable Bluetooth printers.
  mm58,

  /// ~80mm roll, common on counter POS printers.
  mm80,
}

/// One sold item on a [Receipt].
class ReceiptLine {
  /// Creates a line item.
  const ReceiptLine({
    required this.name,
    required this.unitPrice,
    this.quantity = 1,
    this.note,
  }) : assert(quantity > 0, 'quantity must be positive');

  /// Display name.
  final String name;

  /// Units sold.
  final int quantity;

  /// Price per unit, in [Receipt.currency] major units.
  final double unitPrice;

  /// Optional second line (staff, modifier, SKU).
  final String? note;

  /// `quantity * unitPrice`.
  double get amount => quantity * unitPrice;

  /// Copy with selected fields replaced.
  ReceiptLine copyWith({
    String? name,
    int? quantity,
    double? unitPrice,
    String? note,
  }) {
    return ReceiptLine(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      note: note ?? this.note,
    );
  }
}

/// A receipt that [ReceiptView] can render.
class Receipt {
  /// Creates a receipt.
  const Receipt({
    required this.merchant,
    required this.issuedAt,
    required this.lines,
    this.tagline,
    this.address,
    this.reference,
    this.cashier,
    this.taxRate = 0,
    this.serviceChargeRate = 0,
    this.paid = true,
    this.footer = 'Thank you. Please come again.',
    this.qrPayload,
    this.currency = 'RM',
  }) : assert(taxRate >= 0, 'taxRate must be >= 0'),
       assert(serviceChargeRate >= 0, 'serviceChargeRate must be >= 0');

  /// Business name printed at the top.
  final String merchant;

  /// Optional line under the merchant (branch, outlet type).
  final String? tagline;

  /// Optional address block.
  final String? address;

  /// When the sale was closed.
  final DateTime issuedAt;

  /// Order / invoice number.
  final String? reference;

  /// Staff who closed the sale.
  final String? cashier;

  /// Sold items, top to bottom.
  final List<ReceiptLine> lines;

  /// Tax as a fraction of subtotal (e.g. `0.08` for 8% SST).
  final double taxRate;

  /// Service charge as a fraction of subtotal.
  final double serviceChargeRate;

  /// When true, a PAID mark is drawn on the ticket.
  final bool paid;

  /// Closing line under the QR / totals.
  final String footer;

  /// If set, a QR code is drawn (e.g. invoice URL or order id).
  final String? qrPayload;

  /// Currency symbol shown before amounts.
  final String currency;

  /// Sum of line amounts.
  double get subtotal =>
      lines.fold<double>(0, (sum, line) => sum + line.amount);

  /// `subtotal * taxRate`.
  double get tax => subtotal * taxRate;

  /// `subtotal * serviceChargeRate`.
  double get serviceCharge => subtotal * serviceChargeRate;

  /// Amount due.
  double get total => subtotal + tax + serviceCharge;

  /// Copy with selected fields replaced.
  Receipt copyWith({
    String? merchant,
    String? tagline,
    String? address,
    DateTime? issuedAt,
    String? reference,
    String? cashier,
    List<ReceiptLine>? lines,
    double? taxRate,
    double? serviceChargeRate,
    bool? paid,
    String? footer,
    String? qrPayload,
    String? currency,
  }) {
    return Receipt(
      merchant: merchant ?? this.merchant,
      tagline: tagline ?? this.tagline,
      address: address ?? this.address,
      issuedAt: issuedAt ?? this.issuedAt,
      reference: reference ?? this.reference,
      cashier: cashier ?? this.cashier,
      lines: lines ?? this.lines,
      taxRate: taxRate ?? this.taxRate,
      serviceChargeRate: serviceChargeRate ?? this.serviceChargeRate,
      paid: paid ?? this.paid,
      footer: footer ?? this.footer,
      qrPayload: qrPayload ?? this.qrPayload,
      currency: currency ?? this.currency,
    );
  }
}
