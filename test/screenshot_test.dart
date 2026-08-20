import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_kit/receipt_kit.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('JetBrainsMono')
    ..addFont(
      rootBundle.load('packages/receipt_kit/fonts/JetBrainsMono-Regular.ttf'),
    )
    ..addFont(
      rootBundle.load('packages/receipt_kit/fonts/JetBrainsMono-Bold.ttf'),
    );
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);
  testWidgets('writes docs/screenshot.png', (tester) async {
    const key = ValueKey('shot');
    await tester.binding.setSurfaceSize(const Size(520, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: const Color(0xFF121014),
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: ReceiptView(
                  receipt: Receipt(
                    merchant: 'Northside Barbers',
                    tagline: 'Cut · Colour · Care',
                    address: '12 Jalan Ampang\n50450 Kuala Lumpur',
                    issuedAt: DateTime(2026, 8, 20, 15, 42),
                    reference: 'INV-1842',
                    cashier: 'Aisha',
                    taxRate: 0.08,
                    serviceChargeRate: 0.10,
                    qrPayload: 'INV-1842',
                    lines: const [
                      ReceiptLine(
                        name: 'Gentleman cut',
                        unitPrice: 45,
                        note: 'Aisha',
                      ),
                      ReceiptLine(name: 'Beard trim', unitPrice: 18),
                      ReceiptLine(
                        name: 'Clay pomade',
                        quantity: 2,
                        unitPrice: 32,
                        note: 'Retail',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    if (Platform.environment['CI'] == 'true') {
      expect(find.text('NORTHSIDE BARBERS'), findsOneWidget);
      return;
    }

    await tester.runAsync(() async {
      final boundary = tester.firstRenderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('docs/screenshot.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
    });

    expect(File('docs/screenshot.png').existsSync(), isTrue);
  });
}
