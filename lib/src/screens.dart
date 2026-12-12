import 'package:flutter/material.dart';
import 'database.dart';
import 'models.dart';
import 'formatters.dart';

const _green = Color(0xFF087A4B);
const _red = Color(0xFFC34242);

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [DashboardScreen(), CustomersScreen(), AreasScreen(), HistoryScreen(), ReportsScreen()];
  final titles = const ['داشبোর্ড', 'সকল ক্রেতা', 'এলাকার তালিকা', 'লেনদেনের ইতিহাস', 'রিপোর্ট'];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(titles[index], style: const TextStyle(fontWeight: FontWeight.bold))),
    body: IndexedStack(index: index, children: pages),
    floatingActionButton: index == 0 || index == 1
      ? FloatingActionButton.extended(
          onPressed: () => showEntryDialog(context).then((_) { if (mounted) setState(() {}); }),
          backgroundColor: _green, foregroundColor: Colors.white,
          icon: const Icon(Icons.add), label: const Text('নতুন জমা'),
        ) : null,
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (v) => setState(() => index = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'ড্যাশবোর্ড'),
        NavigationDestination(icon: Icon(Icons.people_outline), label: 'ক্রেতা'),
        NavigationDestination(icon: Icon(Icons.place_outlined), label: 'এলাকা'),
        NavigationDestination(icon: Icon(Icons.history), label: 'লেনদেন'),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'রিপোর্ট'),
      ],
    ),
  );
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}
class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, int>> future;
  @override
  void initState() { super.initState(); future = HisabDatabase.instance.summary(); }
  Future<void> refresh() async { setState(() => future = HisabDatabase.instance.summary()); await future; }
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: refresh,
    child: FutureBuilder<Map<String, int>>(
      future: future,
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final s = snap.data!;
        final due = s['due']!;
        final paid = s['paid']!;
        final progress = (due + paid) == 0 ? 0.0 : paid / (due + paid);
        return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), children: [
          const Text('আপনার দোকানের বাকি ও জমার সারসংক্ষেপ', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 3 : 2,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.48,
            children: [
              _SummaryCard('মোট ক্রেতা', bnNumber(s['customers']!), Icons.people_alt_outlined, const Color(0xFFE4F3EC), _green),
              _SummaryCard('মোট এলাকা', bnNumber(s['areas']!), Icons.location_on_outlined, const Color(0xFFE7F1FA), Colors.blue),
              _SummaryCard('মোট বাকি', taka(due), Icons.receipt_long, const Color(0xFFFFF2E1), Colors.orange),
              _SummaryCard('মোট জমা', taka(paid), Icons.volunteer_activism_outlined, const Color(0xFFE4F3EC), _green),
              _SummaryCard('বাকি রয়েছে', taka(due), Icons.account_balance_wallet_outlined, const Color(0xFFFBE9E9), _red),
              _SummaryCard('লেনদেন', bnNumber(s['transactions']!), Icons.swap_horiz, const Color(0xFFEDE9FA), Colors.deepPurple),
            ],
          ),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Expanded(child: Text('আদায়ের অগ্রগতি', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))), Text('${bnNumber((progress * 100).round())}% ', style: const TextStyle(color: _green, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 14),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 12, backgroundColor: const Color(0xFFEAF1EC), color: _green)),
            const SizedBox(height: 8),
            Text('মোট বাকি ও জমার মধ্যে ${taka(paid)} জমা হয়েছে', style: const TextStyle(color: Colors.black54)),
          ]))),
          const SizedBox(height: 20),
          const Text('সাম্প্রতিক লেনদেন', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const RecentEntries(),
        ]);
      },
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(this.title, this.value, this.icon, this.bg, this.color);
  final String title, value;
  final IconData icon;
  final Color bg, color;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Row(children: [Expanded(child: Text(title, style: const TextStyle(color: Colors.black54))), CircleAvatar(radius: 18, backgroundColor: bg, child: Icon(icon, size: 20, color: color))]),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold))),
  ])));
}

class RecentEntries extends StatefulWidget {
  const RecentEntries({super.key});
  @override
  State<RecentEntries> createState() => _RecentEntriesState();
}
class _RecentEntriesState extends State<RecentEntries> {
  @override
  Widget build(BuildContext context) => FutureBuilder<List<LedgerEntry>>(
    future: HisabDatabase.instance.entries(),
    builder: (context, snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      if (snap.data!.isEmpty) return const _EmptyState('এখনো কোনো লেনদেন নেই', 'নতুন জমা বা বাকির হিসাব যোগ করলে এখানে দেখা যাবে।');
      return Column(children: snap.data!.take(5).map((e) => _EntryTile(entry: e)).toList());
    },
  );
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}
class _CustomersScreenState extends State<CustomersScreen> {
  final search = TextEditingController();
  int? area;
  @override
  void dispose() { search.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(padding: const EdgeInsets.all(16), child: TextField(controller: search, onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'নাম, মোবাইল বা ঠিকানা খুঁজুন'))),
    Expanded(child: FutureBuilder<List<Customer>>(
      future: HisabDatabase.instance.customers(query: search.text, areaId: area),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final list = snap.data!;
        if (list.isEmpty) return const _EmptyState('কোনো ক্রেতা পাওয়া যায়নি', 'নতুন ক্রেতা যোগ করতে নিচের বাটন ব্যবহার করুন।');
        return ListView.builder(padding: const EdgeInsets.fromLTRB(16, 0, 16, 90), itemCount: list.length, itemBuilder: (context, i) => Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(backgroundColor: const Color(0xFFE4F3EC), child: Text(list[i].name.isEmpty ? '?' : list[i].name.characters.first, style: const TextStyle(color: _green))),
            title: Text(list[i].name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text([list[i].phone, list[i].areaName, list[i].address].where((x) => x.isNotEmpty).join(' • '), maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Text(taka(list[i].balance), style: TextStyle(color: list[i].balance > 0 ? _red : _green, fontWeight: FontWeight.bold)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CustomerDetailScreen(customerId: list[i].id))).then((_) => setState(() {})),
          ),
        ));
      },
    )),
    Padding(padding: const EdgeInsets.only(bottom: 12), child: FilledButton.icon(onPressed: () => showCustomerDialog(context).then((_) => setState(() {})), icon: const Icon(Icons.person_add_alt_1), label: const Text('নতুন ক্রেতা যোগ করুন'))),
  ]);
}

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});
  final int customerId;
  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}
class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ক্রেতার হিসাব')),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => showEntryDialog(context, customerId: widget.customerId).then((_) => setState(() {})), icon: const Icon(Icons.add), label: const Text('লেনদেন যোগ')),
    body: FutureBuilder<List<Customer>>(
      future: HisabDatabase.instance.customers(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final matches = snap.data!.where((c) => c.id == widget.customerId);
        if (matches.isEmpty) return const _EmptyState('ক্রেতা পাওয়া যায়নি', '');
        final c = matches.first;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            if (c.fatherName.isNotEmpty) Text('পিতা: ${c.fatherName}'),
            if (c.phone.isNotEmpty) Text('মোবাইল: ${c.phone}'),
            if (c.address.isNotEmpty) Text('ঠিকানা: ${c.address}'),
            const SizedBox(height: 10),
            Text('বর্তমান বাকি: ${taka(c.balance)}', style: TextStyle(fontSize: 20, color: c.balance > 0 ? _red : _green, fontWeight: FontWeight.bold)),
          ]))),
          const SizedBox(height: 16),
          const Text('লেনদেনের বিবরণ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          FutureBuilder<List<LedgerEntry>>(future: HisabDatabase.instance.entries(customerId: c.id), builder: (context, tx) {
            if (!tx.hasData) return const Center(child: CircularProgressIndicator());
            if (tx.data!.isEmpty) return const _EmptyState('লেনদেন নেই', 'এই ক্রেতার কোনো লেনদেন যোগ করা হয়নি।');
            return Column(children: tx.data!.map((e) => _EntryTile(entry: e)).toList());
          }),
        ]);
      },
    ),
  );
}

class AreasScreen extends StatefulWidget {
  const AreasScreen({super.key});
  @override
  State<AreasScreen> createState() => _AreasScreenState();
}
class _AreasScreenState extends State<AreasScreen> {
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Area>>(
    future: HisabDatabase.instance.areas(),
    builder: (context, snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      return ListView(padding: const EdgeInsets.all(16), children: [
        FilledButton.icon(onPressed: () => showAreaDialog(context).then((_) => setState(() {})), icon: const Icon(Icons.add_location_alt), label: const Text('নতুন এলাকা যোগ করুন')),
        const SizedBox(height: 12),
        if (snap.data!.isEmpty) const _EmptyState('এখনো এলাকা যোগ করা হয়নি', 'গ্রাহকদের এলাকা অনুযায়ী সাজাতে এলাকা যোগ করুন।'),
        ...snap.data!.map((a) => Card(child: ListTile(
          leading: const Icon(Icons.location_on_outlined, color: _green),
          title: Text(a.name), subtitle: Text('ক্রেতা: ${bnNumber(a.customerCount)} জন'),
          trailing: PopupMenuButton<String>(onSelected: (v) async {
            if (v == 'edit') await showAreaDialog(context, area: a);
            if (v == 'delete') {
              final ok = await confirm(context, 'এলাকা মুছবেন?', 'এলাকার গ্রাহকেরা এলাকা ছাড়া থাকবে।');
              if (ok) await HisabDatabase.instance.deleteArea(a.id);
            }
            if (mounted) setState(() {});
          }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('সম্পাদনা')), PopupMenuItem(value: 'delete', child: Text('মুছুন'))]),
        ))),
      ]);
    },
  );
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}
class _HistoryScreenState extends State<HistoryScreen> {
  String filter = 'all';
  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(padding: const EdgeInsets.all(12), child: SegmentedButton<String>(
      segments: const [ButtonSegment(value: 'all', label: Text('সব')), ButtonSegment(value: 'payment', label: Text('জমা')), ButtonSegment(value: 'credit', label: Text('বাকি'))],
      selected: {filter}, onSelectionChanged: (s) => setState(() => filter = s.first),
    )),
    Expanded(child: FutureBuilder<List<LedgerEntry>>(
      future: HisabDatabase.instance.entries(type: filter == 'all' ? null : filter),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        if (snap.data!.isEmpty) return const _EmptyState('লেনদেনের তথ্য নেই', 'লেনদেন যোগ করলে এখানে দেখা যাবে।');
        return ListView.builder(padding: const EdgeInsets.all(16), itemCount: snap.data!.length, itemBuilder: (_, i) => _EntryTile(entry: snap.data![i]));
      },
    )),
  ]);
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}
class _ReportsScreenState extends State<ReportsScreen> {
  String period = 'month';
  DateTime get start {
    final now = DateTime.now();
    if (period == 'day') return DateTime(now.year, now.month, now.day);
    if (period == 'week') return now.subtract(const Duration(days: 7));
    return DateTime(now.year, now.month, 1);
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, int>>(
    future: HisabDatabase.instance.collectionTotals(start, DateTime.now().add(const Duration(days: 1))),
    builder: (context, snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final totals = snap.data!;
      return ListView(padding: const EdgeInsets.all(16), children: [
        SegmentedButton<String>(segments: const [
          ButtonSegment(value: 'day', label: Text('আজ')),
          ButtonSegment(value: 'week', label: Text('৭ দিন')),
          ButtonSegment(value: 'month', label: Text('মাস')),
        ], selected: {period}, onSelectionChanged: (s) => setState(() => period = s.first)),
        const SizedBox(height: 16),
        _ReportRow('মোট জমা', taka(totals['payment']!), _green),
        const SizedBox(height: 10),
        _ReportRow('মোট বাকিতে বিক্রি', taka(totals['credit']!), _red),
        const SizedBox(height: 10),
        _ReportRow('বর্তমান মোট বাকি', 'হিসাব ড্যাশবোর্ডে দেখুন', Colors.orange),
      ]);
    },
  );
}

class _ReportRow extends StatelessWidget {
  const _ReportRow(this.title, this.value, this.color);
  final String title, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(title: Text(title), trailing: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold))));
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});
  final LedgerEntry entry;
  @override
  Widget build(BuildContext context) {
    final payment = entry.type == 'payment';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: payment ? const Color(0xFFE4F3EC) : const Color(0xFFFBE9E9), child: Icon(payment ? Icons.south_west : Icons.north_east, color: payment ? _green : _red)),
        title: Text(entry.customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${payment ? 'জমা' : 'বাকি'} • ${bnDateTime(entry.createdAt)}${entry.note.isEmpty ? '' : '\n${entry.note}'}', maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Text('${payment ? '+' : '-'}${taka(entry.amount)}', style: TextStyle(color: payment ? _green : _red, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(this.title, this.subtitle);
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.inbox_outlined, size: 44, color: Colors.black38),
    const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    if (subtitle.isNotEmpty) Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
  ]));
}

Future<bool> confirm(BuildContext context, String title, String body) async =>
  await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
    title: Text(title), content: Text(body),
    actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('না')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('হ্যাঁ'))],
  )) ?? false;

Future<void> showCustomerDialog(BuildContext context) async {
  final name = TextEditingController(), phone = TextEditingController(), father = TextEditingController(), address = TextEditingController(), opening = TextEditingController(text: '0');
  int? areaId;
  try {
    final areas = await HisabDatabase.instance.areas();
    if (!context.mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setState) => AlertDialog(
      title: const Text('নতুন ক্রেতা'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'ক্রেতার নাম *')),
        const SizedBox(height: 8), TextField(controller: father, decoration: const InputDecoration(labelText: 'পিতার নাম')),
        const SizedBox(height: 8), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'মোবাইল নম্বর')),
        const SizedBox(height: 8), TextField(controller: address, decoration: const InputDecoration(labelText: 'ঠিকানা')),
        const SizedBox(height: 8), DropdownButtonFormField<int?>(value: areaId, decoration: const InputDecoration(labelText: 'এলাকা'), items: [const DropdownMenuItem(value: null, child: Text('এলাকা নির্বাচন করুন')), ...areas.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))], onChanged: (v) => setState(() => areaId = v)),
        const SizedBox(height: 8), TextField(controller: opening, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'প্রাথমিক বাকি (৳)')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
        FilledButton(onPressed: () async {
          final due = int.tryParse(opening.text.trim());
          if (name.text.trim().isEmpty || due == null || due < 0) return;
          await HisabDatabase.instance.saveCustomer(name: name.text, phone: phone.text, fatherName: father.text, address: address.text, areaId: areaId, openingDue: due);
          if (ctx.mounted) Navigator.pop(ctx);
        }, child: const Text('সংরক্ষণ')),
      ],
    )));
  } finally {
    name.dispose(); phone.dispose(); father.dispose(); address.dispose(); opening.dispose();
  }
}

Future<void> showAreaDialog(BuildContext context, {Area? area}) async {
  final name = TextEditingController(text: area?.name ?? '');
  try {
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: Text(area == null ? 'নতুন এলাকা' : 'এলাকা সম্পাদনা'),
      content: TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'এলাকার নাম')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
        FilledButton(onPressed: () async {
          if (name.text.trim().isEmpty) return;
          await HisabDatabase.instance.saveArea(id: area?.id, name: name.text);
          if (ctx.mounted) Navigator.pop(ctx);
        }, child: const Text('সংরক্ষণ')),
      ],
    ));
  } finally { name.dispose(); }
}

Future<void> showEntryDialog(BuildContext context, {int? customerId}) async {
  final amount = TextEditingController(), note = TextEditingController();
  String type = 'payment', method = 'নগদ';
  int? selected = customerId;
  try {
    final customers = await HisabDatabase.instance.customers();
    if (!context.mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setState) => AlertDialog(
      title: const Text('নতুন লেনদেন'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (customerId == null) DropdownButtonFormField<int>(value: selected, decoration: const InputDecoration(labelText: 'ক্রেতা নির্বাচন করুন'), items: customers.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(), onChanged: (v) => setState(() => selected = v)),
        SegmentedButton<String>(segments: const [ButtonSegment(value: 'payment', label: Text('জমা')), ButtonSegment(value: 'credit', label: Text('বাকি'))], selected: {type}, onSelectionChanged: (s) => setState(() => type = s.first)),
        const SizedBox(height: 10), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'টাকার পরিমাণ (৳)')),
        const SizedBox(height: 8), DropdownButtonFormField<String>(value: method, decoration: const InputDecoration(labelText: 'পদ্ধতি'), items: const ['নগদ', 'বিকাশ', 'নগদ/রকেট', 'ব্যাংক', 'অন্যান্য'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => method = v ?? 'নগদ')),
        const SizedBox(height: 8), TextField(controller: note, maxLines: 2, decoration: const InputDecoration(labelText: 'মন্তব্য (ঐচ্ছিক)')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
        FilledButton(onPressed: () async {
          final value = int.tryParse(amount.text.trim());
          if (selected == null || value == null || value <= 0) return;
          try {
            await HisabDatabase.instance.addEntry(customerId: selected!, type: type, amount: value, note: note.text, method: method);
            if (ctx.mounted) Navigator.pop(ctx);
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('লেনদেন সংরক্ষণ হয়েছে')));
          } catch (e) {
            if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))));
          }
        }, child: const Text('সংরক্ষণ')),
      ],
    )));
  } finally { amount.dispose(); note.dispose(); }
}
