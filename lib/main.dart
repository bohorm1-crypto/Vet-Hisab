import 'package:flutter/material.dart';

void main() {
  runApp(const VetHishabApp());
}

class VetHishabApp extends StatelessWidget {
  const VetHishabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VetHishab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0E8A78),
        scaffoldBackgroundColor: const Color(0xFFF3F7F6),
      ),
      home: const VetDashboardScreen(),
    );
  }
}

class MedicineItem {
  final String name;
  final String company;
  final String batch;
  final String expiry;
  final double buyPrice;
  final double sellPrice;
  int stock;

  MedicineItem({
    required this.name,
    required this.company,
    required this.batch,
    required this.expiry,
    required this.buyPrice,
    required this.sellPrice,
    required this.stock,
  });
}

class SaleRecord {
  final DateTime date;
  final double grossAmount;
  final double costAmount;
  final double discount;
  final double dueAmount;
  final double collectedAmount;

  SaleRecord({
    required this.date,
    required this.grossAmount,
    required this.costAmount,
    required this.discount,
    required this.dueAmount,
    required this.collectedAmount,
  });
}

class ExpenseRecord {
  final DateTime date;
  final String title;
  final double amount;

  ExpenseRecord({
    required this.date,
    required this.title,
    required this.amount,
  });
}

class VetDashboardScreen extends StatefulWidget {
  const VetDashboardScreen({super.key});

  @override
  State<VetDashboardScreen> createState() => _VetDashboardScreenState();
}

class _VetDashboardScreenState extends State<VetDashboardScreen> {
  bool isMonthly = false;
  int navIndex = 0;

  final List<MedicineItem> medicines = [
    MedicineItem(
      name: 'Renamycin Injection',
      company: 'Incepta',
      batch: 'RN-204',
      expiry: '02/2027',
      buyPrice: 180,
      sellPrice: 230,
      stock: 12,
    ),
    MedicineItem(
      name: 'Cipro-A Vet Bolus',
      company: 'Acme',
      batch: 'CA-912',
      expiry: '11/2026',
      buyPrice: 90,
      sellPrice: 120,
      stock: 24,
    ),
    MedicineItem(
      name: 'Moxacillin Powder (100g)',
      company: 'Square Vet',
      batch: 'MX-510',
      expiry: '05/2027',
      buyPrice: 310,
      sellPrice: 390,
      stock: 6,
    ),
  ];

  late final List<SaleRecord> sales;
  late final List<ExpenseRecord> expenses;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    sales = [
      SaleRecord(
        date: now,
        grossAmount: 12450,
        costAmount: 9600,
        discount: 420,
        dueAmount: 3200,
        collectedAmount: 1800,
      ),
      SaleRecord(
        date: now.subtract(const Duration(days: 5)),
        grossAmount: 48500,
        costAmount: 37800,
        discount: 1650,
        dueAmount: 9400,
        collectedAmount: 12500,
      ),
    ];
    expenses = [
      ExpenseRecord(date: now, title: 'বিদ্যুৎ ও যাতায়াত', amount: 750),
      ExpenseRecord(date: now.subtract(const Duration(days: 4)), title: 'দোকান ভাড়া (অংশ)', amount: 6500),
    ];
  }

  bool _inPeriod(DateTime d) {
    final now = DateTime.now();
    if (isMonthly) {
      return d.year == now.year && d.month == now.month;
    }
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  double get totalSales => sales
      .where((s) => _inPeriod(s.date))
      .fold(0, (sum, s) => sum + s.grossAmount);

  double get totalDiscount => sales
      .where((s) => _inPeriod(s.date))
      .fold(0, (sum, s) => sum + s.discount);

  double get totalExpenses => expenses
      .where((e) => _inPeriod(e.date))
      .fold(0, (sum, e) => sum + e.amount);

  double get totalDue => sales
      .where((s) => _inPeriod(s.date))
      .fold(0, (sum, s) => sum + s.dueAmount);

  double get totalReceivableCollected => sales
      .where((s) => _inPeriod(s.date))
      .fold(0, (sum, s) => sum + s.collectedAmount);

  double get totalProfit {
    final grossMargin = sales
        .where((s) => _inPeriod(s.date))
        .fold(0.0, (sum, s) => sum + (s.grossAmount - s.costAmount - s.discount));
    return grossMargin - totalExpenses;
  }

  String _formatTk(double value) {
    final intVal = value.round();
    final raw = intVal.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) buf.write(',');
      buf.write(raw[i]);
    }
    return '${intVal < 0 ? '-' : ''}৳$buf';
  }

  void _openSaleDialog() {
    MedicineItem selected = medicines.first;
    final qtyCtrl = TextEditingController(text: '1');
    final discCtrl = TextEditingController(text: '0');
    final dueCtrl = TextEditingController(text: '0');
    final paidFromOldDueCtrl = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('বিক্রি / POS'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<MedicineItem>(
                  value: selected,
                  items: medicines
                      .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text('${m.name} (${m.stock} বাকি)'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => selected = v);
                  },
                  decoration: const InputDecoration(labelText: 'ওষুধ নির্বাচন'),
                ),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'পরিমাণ (Unit/Strip)'),
                ),
                TextField(
                  controller: discCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'ডিসকাউন্ট (৳)'),
                ),
                TextField(
                  controller: dueCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'আজকের বাকি (৳)'),
                ),
                TextField(
                  controller: paidFromOldDueCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'পুরনো বাকি আদায় / পাওনা (৳)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
            FilledButton(
              onPressed: () {
                final qty = int.tryParse(qtyCtrl.text) ?? 1;
                final disc = double.tryParse(discCtrl.text) ?? 0;
                final due = double.tryParse(dueCtrl.text) ?? 0;
                final collected = double.tryParse(paidFromOldDueCtrl.text) ?? 0;
                final actualQty = qty > selected.stock ? selected.stock : qty;

                setState(() {
                  selected.stock -= actualQty;
                  sales.add(
                    SaleRecord(
                      date: DateTime.now(),
                      grossAmount: selected.sellPrice * actualQty,
                      costAmount: selected.buyPrice * actualQty,
                      discount: disc,
                      dueAmount: due,
                      collectedAmount: collected,
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('সেভ করুন'),
            ),
          ],
        ),
      ),
    );
  }

  void _openStockEntryDialog() {
    final nameCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final batchCtrl = TextEditingController();
    final expiryCtrl = TextEditingController(text: '12/2027');
    final buyCtrl = TextEditingController();
    final sellCtrl = TextEditingController();
    final stockCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('নতুন স্টক এন্ট্রি (ম্যানুয়াল)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'ওষুধের নাম')),
              TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'কোম্পানি')),
              TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'ব্যাচ নম্বর')),
              TextField(controller: expiryCtrl, decoration: const InputDecoration(labelText: 'মেয়াদ (MM/YYYY)')),
              TextField(controller: buyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'কেনা দাম (৳)')),
              TextField(controller: sellCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'বিক্রয় দাম (৳)')),
              TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'স্টক পরিমাণ')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              setState(() {
                medicines.insert(
                  0,
                  MedicineItem(
                    name: nameCtrl.text.trim(),
                    company: companyCtrl.text.trim().isEmpty ? 'General' : companyCtrl.text.trim(),
                    batch: batchCtrl.text.trim().isEmpty ? 'B-01' : batchCtrl.text.trim(),
                    expiry: expiryCtrl.text.trim(),
                    buyPrice: double.tryParse(buyCtrl.text) ?? 0,
                    sellPrice: double.tryParse(sellCtrl.text) ?? 0,
                    stock: int.tryParse(stockCtrl.text) ?? 0,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('যোগ করুন'),
          ),
        ],
      ),
    );
  }

  void _openExpenseDialog() {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('খরচ যোগ করুন'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'খরচের বিবরণ')),
            TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'টাকা (৳)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          FilledButton(
            onPressed: () {
              final amt = double.tryParse(amtCtrl.text) ?? 0;
              if (amt <= 0) return;
              setState(() {
                expenses.add(
                  ExpenseRecord(
                    date: DateTime.now(),
                    title: titleCtrl.text.trim().isEmpty ? 'দৈনিক খরচ' : titleCtrl.text.trim(),
                    amount: amt,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('সেভ করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefix = isMonthly ? 'মাসিক' : 'আজকের';

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A6C5D), Color(0xFF19A98C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.pets, color: Colors.white, size: 28),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ভেট হিসাব', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('VetHishab • Offline Auto Ledger', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _ToggleBtn(label: 'আজকের হিসাব', active: !isMonthly, onTap: () => setState(() => isMonthly = false))),
                      Expanded(child: _ToggleBtn(label: 'মাসিক হিসাব', active: isMonthly, onTap: () => setState(() => isMonthly = true))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.55,
                  children: [
                    _StatCard(title: '$prefix বিক্রি', value: _formatTk(totalSales), colors: const [Color(0xFF149E76), Color(0xFF28C79B)]),
                    _StatCard(title: '$prefix লাভ', value: _formatTk(totalProfit), colors: const [Color(0xFFE09F1F), Color(0xFFF3C346)]),
                    _StatCard(title: '$prefix ডিসকাউন্ট', value: _formatTk(totalDiscount), colors: const [Color(0xFF1B88C9), Color(0xFF3FB2F0)]),
                    _StatCard(title: '$prefix খরচ', value: _formatTk(totalExpenses), colors: const [Color(0xFFD95338), Color(0xFFF07B56)]),
                    _StatCard(title: '$prefix বাকি', value: _formatTk(totalDue), colors: const [Color(0xFFC94A6A), Color(0xFFE97490)]),
                    _StatCard(title: '$prefix পাওনা / আদায়', value: _formatTk(totalReceivableCollected), colors: const [Color(0xFF5D46C9), Color(0xFF8B73F5)]),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _ActionTile(
                        title: 'বিক্রি / POS',
                        icon: Icons.point_of_sale,
                        colors: const [Color(0xFFF39C12), Color(0xFFF8C471)],
                        onTap: _openSaleDialog,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionTile(
                        title: 'নতুন স্টক এন্ট্রি',
                        icon: Icons.inventory_2,
                        colors: const [Color(0xFF0E8A78), Color(0xFF2EC4B6)],
                        onTap: _openStockEntryDialog,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _ActionTile(
                  title: 'খরচ যোগ করুন (দৈনিক/মাসিক লাভে অটো হিসাব হবে)',
                  icon: Icons.receipt_long,
                  colors: const [Color(0xFF34495E), Color(0xFF5D6D7E)],
                  onTap: _openExpenseDialog,
                ),
                const SizedBox(height: 16),
                const Text('স্টক ও মেয়াদ তালিকা', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...medicines.map(
                  (m) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.medication, color: Color(0xFF0E8A78)),
                      title: Text('${m.name} (${m.company})'),
                      subtitle: Text('Batch: ${m.batch} • Exp: ${m.expiry}'),
                      trailing: Text('${m.stock} বাকি', style: TextStyle(fontWeight: FontWeight.bold, color: m.stock <= 10 ? Colors.red : Colors.teal)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navIndex,
        onDestinationSelected: (i) {
          setState(() => navIndex = i);
          if (i == 1) _openSaleDialog();
          if (i == 2) _openStockEntryDialog();
          if (i == 3) _openExpenseDialog();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'হোম'),
          NavigationDestination(icon: Icon(Icons.shopping_cart), label: 'বিক্রি'),
          NavigationDestination(icon: Icon(Icons.add_box), label: 'স্টক'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: 'খরচ'),
        ],
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToggleBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: active ? const Color(0xFF0A6C5D) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final List<Color> colors;

  const _StatCard({required this.title, required this.value, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _ActionTile({required this.title, required this.icon, required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
