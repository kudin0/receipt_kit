import 'package:flutter/material.dart';
import 'package:receipt_kit/receipt_kit.dart';

void main() => runApp(const ReceiptKitDemo());

class ReceiptKitDemo extends StatelessWidget {
  const ReceiptKitDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'receipt_kit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4A574),
          brightness: Brightness.dark,
          surface: const Color(0xFF161418),
        ),
        scaffoldBackgroundColor: const Color(0xFF121014),
      ),
      home: const _Studio(),
    );
  }
}

class _Studio extends StatefulWidget {
  const _Studio();

  @override
  State<_Studio> createState() => _StudioState();
}

class _StudioState extends State<_Studio> {
  ReceiptPaperSize _paper = ReceiptPaperSize.mm80;
  bool _paid = true;
  double _tax = 0.08;
  double _service = 0.10;
  final _merchant = TextEditingController(text: 'Northside Barbers');
  final _tagline = TextEditingController(text: 'Cut · Colour · Care');
  final _cashier = TextEditingController(text: 'Aisha');

  List<ReceiptLine> _lines = [
    const ReceiptLine(
      name: 'Gentleman cut',
      quantity: 1,
      unitPrice: 45,
      note: 'Aisha',
    ),
    const ReceiptLine(name: 'Beard trim', quantity: 1, unitPrice: 18),
    const ReceiptLine(
      name: 'Clay pomade',
      quantity: 2,
      unitPrice: 32,
      note: 'Retail',
    ),
  ];

  static const _catalog = <ReceiptLine>[
    ReceiptLine(name: 'Gentleman cut', unitPrice: 45),
    ReceiptLine(name: 'Skin fade', unitPrice: 55),
    ReceiptLine(name: 'Beard trim', unitPrice: 18),
    ReceiptLine(name: 'Hot towel shave', unitPrice: 38),
    ReceiptLine(name: 'Clay pomade', unitPrice: 32),
  ];

  @override
  void dispose() {
    _merchant.dispose();
    _tagline.dispose();
    _cashier.dispose();
    super.dispose();
  }

  Receipt get _receipt => Receipt(
    merchant: _merchant.text.trim().isEmpty
        ? 'Merchant'
        : _merchant.text.trim(),
    tagline: _tagline.text.trim().isEmpty ? null : _tagline.text.trim(),
    address: '12 Jalan Ampang\n50450 Kuala Lumpur',
    issuedAt: DateTime(2026, 8, 20, 15, 42),
    reference: 'INV-1842',
    cashier: _cashier.text.trim().isEmpty ? null : _cashier.text.trim(),
    lines: _lines,
    taxRate: _tax,
    serviceChargeRate: _service,
    paid: _paid,
    qrPayload: 'https://example.com/r/INV-1842',
    footer: 'Thank you. Walk-ins welcome.',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 900;
            final preview = _PreviewPane(receipt: _receipt, paper: _paper);
            final controls = _Controls(
              merchant: _merchant,
              tagline: _tagline,
              cashier: _cashier,
              paper: _paper,
              paid: _paid,
              tax: _tax,
              service: _service,
              lines: _lines,
              catalog: _catalog,
              onPaper: (value) => setState(() => _paper = value),
              onPaid: (value) => setState(() => _paid = value),
              onTax: (value) => setState(() => _tax = value),
              onService: (value) => setState(() => _service = value),
              onChanged: () => setState(() {}),
              onAdd: (line) => setState(() => _lines = [..._lines, line]),
              onRemove: (index) {
                setState(() {
                  final next = [..._lines]..removeAt(index);
                  if (next.isNotEmpty) _lines = next;
                });
              },
            );

            if (stacked) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const _Title(),
                  const SizedBox(height: 20),
                  preview,
                  const SizedBox(height: 28),
                  controls,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 380,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(28, 28, 16, 28),
                    children: [
                      const _Title(),
                      const SizedBox(height: 24),
                      controls,
                    ],
                  ),
                ),
                Expanded(child: preview),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'receipt_kit',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Live POS ticket preview. Edit the sale — the paper updates.',
          style: TextStyle(color: Color(0xFFB3A99A), height: 1.35),
        ),
      ],
    );
  }
}

class _PreviewPane extends StatelessWidget {
  const _PreviewPane({required this.receipt, required this.paper});

  final Receipt receipt;
  final ReceiptPaperSize paper;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.2),
          radius: 0.9,
          colors: [Color(0xFF2A2420), Color(0xFF121014)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
          child: ReceiptView(receipt: receipt, paperSize: paper),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.merchant,
    required this.tagline,
    required this.cashier,
    required this.paper,
    required this.paid,
    required this.tax,
    required this.service,
    required this.lines,
    required this.catalog,
    required this.onPaper,
    required this.onPaid,
    required this.onTax,
    required this.onService,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
  });

  final TextEditingController merchant;
  final TextEditingController tagline;
  final TextEditingController cashier;
  final ReceiptPaperSize paper;
  final bool paid;
  final double tax;
  final double service;
  final List<ReceiptLine> lines;
  final List<ReceiptLine> catalog;
  final ValueChanged<ReceiptPaperSize> onPaper;
  final ValueChanged<bool> onPaid;
  final ValueChanged<double> onTax;
  final ValueChanged<double> onService;
  final VoidCallback onChanged;
  final ValueChanged<ReceiptLine> onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<ReceiptPaperSize>(
          segments: const [
            ButtonSegment(value: ReceiptPaperSize.mm58, label: Text('58mm')),
            ButtonSegment(value: ReceiptPaperSize.mm80, label: Text('80mm')),
          ],
          selected: {paper},
          onSelectionChanged: (value) => onPaper(value.first),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Mark as paid'),
          value: paid,
          onChanged: onPaid,
        ),
        TextField(
          controller: merchant,
          decoration: const InputDecoration(labelText: 'Merchant'),
          onChanged: (_) => onChanged(),
        ),
        TextField(
          controller: tagline,
          decoration: const InputDecoration(labelText: 'Tagline'),
          onChanged: (_) => onChanged(),
        ),
        TextField(
          controller: cashier,
          decoration: const InputDecoration(labelText: 'Cashier'),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 16),
        _SliderRow(
          label: 'SST ${(tax * 100).round()}%',
          value: tax,
          onChanged: onTax,
        ),
        _SliderRow(
          label: 'Service ${(service * 100).round()}%',
          value: service,
          onChanged: onService,
        ),
        const SizedBox(height: 8),
        const Text('Line items', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...[
          for (var i = 0; i < lines.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(lines[i].name),
              subtitle: Text(
                '${lines[i].quantity} × RM ${lines[i].unitPrice.toStringAsFixed(0)}',
              ),
              trailing: IconButton(
                tooltip: 'Remove',
                onPressed: lines.length == 1 ? null : () => onRemove(i),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in catalog)
              ActionChip(label: Text(item.name), onPressed: () => onAdd(item)),
          ],
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Slider(value: value, max: 0.2, divisions: 20, onChanged: onChanged),
      ],
    );
  }
}
