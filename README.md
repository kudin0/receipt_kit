# receipt_kit

Flutter widgets that draw a **POS ticket as thermal paper** — 58mm or 80mm, live on screen.

This is a public sample of how I think about shop-floor UI: the merchant should see the same ticket the printer will eat, including tax, service charge, a paid mark, and a QR for the invoice.

It does **not** contain Tunai source. It does not talk to a printer. It is a preview layer you can drop above an ESC/POS send path.

[Live demo](https://kudin0.github.io/receipt_kit/) · [API](https://github.com/kudin0/receipt_kit/blob/main/lib/receipt_kit.dart)

![Thermal receipt preview](docs/screenshot.png)

## Why it exists

I ship Flutter POS apps at [JulyTech / Tunai](https://tunai.io). Hardware and private product code stay private. This package is the slice that is safe to show: layout, money math, and a preview widget a hiring manager can run in one command.

## Use

```dart
import 'package:receipt_kit/receipt_kit.dart';

ReceiptView(
  paperSize: ReceiptPaperSize.mm80,
  receipt: Receipt(
    merchant: 'Northside Barbers',
    tagline: 'Cut · Colour · Care',
    address: '12 Jalan Ampang, Kuala Lumpur',
    issuedAt: DateTime.now(),
    reference: 'INV-1842',
    cashier: 'Aisha',
    taxRate: 0.08,
    serviceChargeRate: 0.10,
    qrPayload: 'https://example.com/r/INV-1842',
    lines: const [
      ReceiptLine(name: 'Gentleman cut', unitPrice: 45, note: 'Aisha'),
      ReceiptLine(name: 'Clay pomade', quantity: 2, unitPrice: 32),
    ],
  ),
)
```

`Receipt.subtotal`, `.tax`, `.serviceCharge`, and `.total` are derived. `ReceiptView` is a widget, not a print driver.

## Run the studio

```bash
git clone https://github.com/kudin0/receipt_kit.git
cd receipt_kit/example
flutter run -d chrome   # or macos
```

Toggle paper width, SST, service charge, and line items. The ticket updates in place.

JetBrains Mono is bundled under its [SIL Open Font License](fonts/OFL.txt).

## Layout

```
lib/
  receipt_kit.dart          public API
  src/receipt.dart          Receipt / ReceiptLine
  src/receipt_view.dart     thermal paper widget
  src/receipt_theme.dart    cream paper + ink
example/                    live studio
test/                       totals + widget tests
```

## Stack

Flutter · Dart · widget tests · GitHub Actions (`analyze` + `test`) · GitHub Pages demo

---

Built by [Izzudin Zamri](https://github.com/kudin0) · Flutter engineer at JulyTech (Tunai) · [LinkedIn](https://www.linkedin.com/in/izzudinzamri/)
