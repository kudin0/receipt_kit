import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'receipt.dart';
import 'receipt_theme.dart';
import 'serrated_clipper.dart';

/// Renders a [Receipt] as on-screen thermal paper.
///
/// This is a **preview** widget. It does not talk to a printer or emit
/// ESC/POS bytes — it exists so a POS UI can show the ticket before
/// (or without) printing.
class ReceiptView extends StatelessWidget {
  /// Creates a receipt preview.
  const ReceiptView({
    super.key,
    required this.receipt,
    this.paperSize = ReceiptPaperSize.mm80,
    this.theme = ReceiptTheme.thermal,
  });

  /// Data to print on the ticket.
  final Receipt receipt;

  /// Preview width (58mm or 80mm roll).
  final ReceiptPaperSize paperSize;

  /// Paper / ink colors.
  final ReceiptTheme theme;

  @override
  Widget build(BuildContext context) {
    final width = ReceiptTheme.widthFor(paperSize);

    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 28,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: ClipPath(
          clipper: const SerratedClipper(),
          child: ColoredBox(
            color: theme.paper,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 26),
              child: DefaultTextStyle(
                style: _ink(13),
                child: Stack(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(receipt: receipt, theme: theme),
                        _Dash(theme: theme),
                        _Meta(receipt: receipt, theme: theme),
                        _Dash(theme: theme),
                        ...receipt.lines.map(
                          (line) => _LineRow(
                            line: line,
                            receipt: receipt,
                            theme: theme,
                          ),
                        ),
                        _Dash(theme: theme),
                        _Totals(receipt: receipt, theme: theme),
                        if (receipt.qrPayload != null) ...[
                          const SizedBox(height: 12),
                          Center(
                            child: QrImageView(
                              data: receipt.qrPayload!,
                              size: 88,
                              backgroundColor: theme.paper,
                              eyeStyle: QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: theme.ink,
                              ),
                              dataModuleStyle: QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: theme.ink,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          receipt.footer,
                          textAlign: TextAlign.center,
                          style: _muted(11),
                        ),
                      ],
                    ),
                    if (receipt.paid)
                      Positioned(
                        right: 0,
                        top: 72,
                        child: IgnorePointer(
                          child: Transform.rotate(
                            angle: -0.35,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: theme.stamp,
                                  width: 2.5,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'PAID',
                                style: TextStyle(
                                  color: theme.stamp,
                                  fontFamily: theme.fontFamily,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle _ink(double size) => TextStyle(
    color: theme.ink,
    fontFamily: theme.fontFamily,
    fontSize: size,
    height: 1.25,
  );

  TextStyle _muted(double size) => _ink(size).copyWith(color: theme.muted);
}

class _Header extends StatelessWidget {
  const _Header({required this.receipt, required this.theme});

  final Receipt receipt;
  final ReceiptTheme theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          receipt.merchant.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: theme.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: theme.ink,
          ),
        ),
        if (receipt.tagline != null) ...[
          const SizedBox(height: 2),
          Text(
            receipt.tagline!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: theme.fontFamily,
              fontSize: 11,
              color: theme.muted,
            ),
          ),
        ],
        if (receipt.address != null) ...[
          const SizedBox(height: 6),
          Text(
            receipt.address!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: theme.fontFamily,
              fontSize: 11,
              height: 1.3,
              color: theme.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.receipt, required this.theme});

  final Receipt receipt;
  final ReceiptTheme theme;

  @override
  Widget build(BuildContext context) {
    final issued = receipt.issuedAt;
    final date =
        '${issued.year.toString().padLeft(4, '0')}-'
        '${issued.month.toString().padLeft(2, '0')}-'
        '${issued.day.toString().padLeft(2, '0')}  '
        '${issued.hour.toString().padLeft(2, '0')}:'
        '${issued.minute.toString().padLeft(2, '0')}';

    return Column(
      children: [
        _kv('Date', date),
        if (receipt.reference != null) _kv('Ref', receipt.reference!),
        if (receipt.cashier != null) _kv('Cashier', receipt.cashier!),
      ],
    );
  }

  Widget _kv(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Text(
            key,
            style: TextStyle(
              fontFamily: theme.fontFamily,
              fontSize: 11,
              color: theme.muted,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontFamily: theme.fontFamily,
              fontSize: 11,
              color: theme.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.receipt,
    required this.theme,
  });

  final ReceiptLine line;
  final Receipt receipt;
  final ReceiptTheme theme;

  @override
  Widget build(BuildContext context) {
    final qty = line.quantity == 1 ? '' : '${line.quantity} x ';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '$qty${line.name}',
                  style: TextStyle(
                    fontFamily: theme.fontFamily,
                    fontSize: 13,
                    color: theme.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _money(receipt.currency, line.amount),
                style: TextStyle(
                  fontFamily: theme.fontFamily,
                  fontSize: 13,
                  color: theme.ink,
                ),
              ),
            ],
          ),
          if (line.note != null)
            Text(
              line.note!,
              style: TextStyle(
                fontFamily: theme.fontFamily,
                fontSize: 10,
                color: theme.muted,
              ),
            ),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.receipt, required this.theme});

  final Receipt receipt;
  final ReceiptTheme theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row('Subtotal', receipt.subtotal, emphasize: false),
        if (receipt.taxRate > 0)
          _row(
            'SST ${(receipt.taxRate * 100).toStringAsFixed(0)}%',
            receipt.tax,
            emphasize: false,
          ),
        if (receipt.serviceChargeRate > 0)
          _row(
            'Service ${(receipt.serviceChargeRate * 100).toStringAsFixed(0)}%',
            receipt.serviceCharge,
            emphasize: false,
          ),
        const SizedBox(height: 4),
        _row('TOTAL', receipt.total, emphasize: true),
      ],
    );
  }

  Widget _row(String label, double amount, {required bool emphasize}) {
    final style = TextStyle(
      fontFamily: theme.fontFamily,
      fontSize: emphasize ? 15 : 12,
      fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
      color: theme.ink,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(_money(receipt.currency, amount), style: style),
        ],
      ),
    );
  }
}

class _Dash extends StatelessWidget {
  const _Dash({required this.theme});

  final ReceiptTheme theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: CustomPaint(
        painter: _DashPainter(color: theme.ink.withValues(alpha: 0.35)),
        size: const Size(double.infinity, 1),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => color != oldDelegate.color;
}

String _money(String currency, double amount) {
  return '$currency ${amount.toStringAsFixed(2)}';
}
