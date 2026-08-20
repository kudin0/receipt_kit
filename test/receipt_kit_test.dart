import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_kit/receipt_kit.dart';

Receipt _sample() {
  return Receipt(
    merchant: 'Northside Barbers',
    tagline: 'Cut · Colour · Care',
    issuedAt: DateTime(2026, 8, 20, 15, 42),
    reference: 'INV-1842',
    cashier: 'Aisha',
    taxRate: 0.08,
    serviceChargeRate: 0.10,
    qrPayload: 'INV-1842',
    lines: const [
      ReceiptLine(name: 'Gentleman cut', unitPrice: 45),
      ReceiptLine(name: 'Clay pomade', quantity: 2, unitPrice: 32),
    ],
  );
}

void main() {
  test('totals include tax and service on subtotal', () {
    final receipt = _sample();
    expect(receipt.subtotal, 109);
    expect(receipt.tax, closeTo(8.72, 0.001));
    expect(receipt.serviceCharge, closeTo(10.9, 0.001));
    expect(receipt.total, closeTo(128.62, 0.001));
  });

  test('copyWith replaces lines without mutating the original', () {
    final original = _sample();
    final updated = original.copyWith(
      lines: [
        ...original.lines,
        const ReceiptLine(name: 'Beard trim', unitPrice: 18),
      ],
    );
    expect(original.lines, hasLength(2));
    expect(updated.lines, hasLength(3));
    expect(updated.subtotal, 127);
  });

  testWidgets('ReceiptView paints merchant, totals, and paid stamp', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: ReceiptView(receipt: _sample())),
        ),
      ),
    );

    expect(find.text('NORTHSIDE BARBERS'), findsOneWidget);
    expect(find.text('PAID'), findsOneWidget);
    expect(find.textContaining('TOTAL'), findsOneWidget);
    expect(find.textContaining('Clay pomade'), findsOneWidget);
  });

  testWidgets('unpaid receipts omit the stamp', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ReceiptView(receipt: _sample().copyWith(paid: false)),
          ),
        ),
      ),
    );

    expect(find.text('PAID'), findsNothing);
  });
}
