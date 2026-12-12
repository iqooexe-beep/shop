
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'database.dart';
import 'models.dart';
import 'formatters.dart';
import 'report_service.dart';
import 'settings_service.dart';

const _green = Color(0xFF087A4B);
const _red = Color(0xFFC34242);

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int index = 0;

  final List<Widget> pages = const [
    DashboardScreen(),
    JomaScreen(),
    CustomersScreen(),
    AreasScreen(),
    HistoryScreen(),
    ReportsScreen(),
    SettingsScreen(),
  ];

  final List<String> titles = const [
    'ড্যাশবোর্ড',
    'নতুন জমা',
    'ক্রেতা',
    'এলাকা',
    'লেনদেনের ইতিহাস',
    'রিপোর্ট',
    'সেটিংস',
  ];

  void selectPage(int value) {
    if (value < 0 || value >= pages.length) return;

    setState(() => index = value);
    _scaffoldKey.currentState?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          titles[index],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          tooltip: 'মেনু খুলুন',
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                color: _green,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.storefront, color: Colors.white, size: 38),
                    SizedBox(height: 12),
                    Text(
                      'দোকানের হিসাব',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'আপনার দোকানের সম্পূর্ণ হিসাব',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              _drawerItem(
                icon: Icons.dashboard_outlined,
                title: 'ড্যাশবোর্ড',
                selected: index == 0,
                onTap: () => selectPage(0),
              ),
              _drawerItem(
                icon: Icons.add_circle_outline,
                title: 'জমা',
                selected: index == 1,
                onTap: () => selectPage(1),
              ),
              const Divider(height: 20),
              _drawerItem(
                icon: Icons.people_outline,
                title: 'ক্রেতা',
                selected: index == 2,
                onTap: () => selectPage(2),
              ),
              _drawerItem(
                icon: Icons.location_on_outlined,
                title: 'এলাকা',
                selected: index == 3,
                onTap: () => selectPage(3),
              ),
              _drawerItem(
                icon: Icons.history,
                title: 'লেনদেনের ইতিহাস',
                selected: index == 4,
                onTap: () => selectPage(4),
              ),
              _drawerItem(
                icon: Icons.bar_chart,
                title: 'রিপোর্ট',
                selected: index == 5,
                onTap: () => selectPage(5),
              ),
              _drawerItem(
                icon: Icons.settings_outlined,
                title: 'সেটিংস',
                selected: index == 6,
                onTap: () => selectPage(6),
              ),
              const Divider(height: 20),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Text(
                  'দোকানের হিসাব',
                  style: TextStyle(color: Colors.black45),
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(index: index, children: pages),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: selected ? _green : Colors.black54),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? _green : null,
        ),
      ),
      selected: selected,
      selectedTileColor: const Color(0xFFE4F3EC),
      onTap: onTap,
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, int>> future;

  @override
  void initState() {
    super.initState();
    future = HisabDatabase.instance.summary();
  }

  Future<void> refresh() async {
    setState(() => future = HisabDatabase.instance.summary());
    await future;
  }

  String liveDate() => DateFormat('d MMMM', 'en_US').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: refresh,
      child: FutureBuilder<Map<String, int>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return const Center(child: Text('তথ্য লোড করা যায়নি'));
          }

          final s = snap.data!;
          final due = s['due']!;
          final paid = s['paid']!;
          final progress =
              (due + paid) == 0 ? 0.0 : paid / (due + paid);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Card(
                color: _green,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Colors.white,
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'আজকের তারিখ',
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              liveDate(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.storefront,
                        color: Colors.white70,
                        size: 30,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'আপনার দোকানের হিসাব',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount:
                    MediaQuery.sizeOf(context).width > 600 ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _SummaryCard(
                    'মোট ক্রেতা',
                    bnNumber(s['customers']!),
                    Icons.people_alt_outlined,
                    const Color(0xFFE4F3EC),
                    _green,
                  ),
                  _SummaryCard(
                    'মোট এলাকা',
                    bnNumber(s['areas']!),
                    Icons.location_on_outlined,
                    const Color(0xFFE7F1FA),
                    Colors.blue,
                  ),
                  _SummaryCard(
                    'মোট বাকি',
                    taka(due),
                    Icons.receipt_long,
                    const Color(0xFFFFF2E1),
                    Colors.orange,
                  ),
                  _SummaryCard(
                    'মোট জমা',
                    taka(paid),
                    Icons.volunteer_activism_outlined,
                    const Color(0xFFE4F3EC),
                    _green,
                  ),
                  _SummaryCard(
                    'বাকি রয়েছে',
                    taka(due),
                    Icons.account_balance_wallet_outlined,
                    const Color(0xFFFBE9E9),
                    _red,
                  ),
                  _SummaryCard(
                    'লেনদেন',
                    bnNumber(s['transactions']!),
                    Icons.swap_horiz,
                    const Color(0xFFEDE9FA),
                    Colors.deepPurple,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'আদায়ের অগ্রগতি',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Text(
                            '${bnNumber((progress * 100).round())}%',
                            style: const TextStyle(
                              color: _green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 12,
                          backgroundColor: const Color(0xFFEAF1EC),
                          color: _green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'মোট বাকি ও জমার মধ্যে ${taka(paid)} জমা হয়েছে',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'সাম্প্রতিক লেনদেন',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const RecentEntries(),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
    this.title,
    this.value,
    this.icon,
    this.bg,
    this.color,
  );

  final String title;
  final String value;
  final IconData icon;
  final Color bg;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ),
                CircleAvatar(
                  radius: 17,
                  backgroundColor: bg,
                  child: Icon(icon, size: 19, color: color),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecentEntries extends StatelessWidget {
  const RecentEntries({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LedgerEntry>>(
      future: HisabDatabase.instance.entries(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return const Text('লেনদেন লোড করা যায়নি');
        }

        if (snap.data!.isEmpty) {
          return const _EmptyState(
            'এখনো কোনো লেনদেন নেই',
            'নতুন জমা বা বাকির হিসাব যোগ করলে এখানে দেখা যাবে।',
          );
        }

        return Column(
          children: snap.data!
              .take(5)
              .map((entry) => _EntryTile(entry: entry))
              .toList(),
        );
      },
    );
  }
}

class JomaScreen extends StatefulWidget {
  const JomaScreen({super.key});

  @override
  State<JomaScreen> createState() => _JomaScreenState();
}

class _JomaScreenState extends State<JomaScreen> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: () async {
            await showEntryDialog(context);
            if (mounted) setState(() {});
          },
          icon: const Icon(Icons.add),
          label: const Text('নতুন জমা যোগ করুন'),
          style: FilledButton.styleFrom(
            backgroundColor: _green,
            minimumSize: const Size.fromHeight(52),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'সাম্প্রতিক জমা',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<LedgerEntry>>(
          future: HisabDatabase.instance.entries(type: 'payment'),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snap.hasError) {
              return const Text('জমার তথ্য লোড করা যায়নি');
            }

            if (snap.data!.isEmpty) {
              return const _EmptyState(
                'এখনো কোনো জমা নেই',
                'নতুন জমা যোগ করলে এখানে দেখা যাবে।',
              );
            }

            return Column(
              children: snap.data!
                  .map((entry) => _EntryTile(entry: entry))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> reload() async {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'নাম, মোবাইল বা ঠিকানা খুঁজুন',
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Customer>>(
            future: HisabDatabase.instance.customers(query: search.text),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snap.hasError) {
                return const Center(child: Text('ক্রেতার তথ্য লোড করা যায়নি'));
              }

              final list = snap.data!;

              if (list.isEmpty) {
                return const _EmptyState(
                  'কোনো ক্রেতা পাওয়া যায়নি',
                  'নতুন ক্রেতা যোগ করুন।',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final customer = list[i];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE4F3EC),
                        child: Text(
                          customer.name.isEmpty
                              ? '?'
                              : customer.name.characters.first,
                          style: const TextStyle(color: _green),
                        ),
                      ),
                      title: Text(
                        customer.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        [
                          customer.phone,
                          customer.areaName,
                          customer.address,
                        ].where((value) => value.isNotEmpty).join(' • '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            taka(customer.balance),
                            style: TextStyle(
                              color: customer.balance > 0 ? _red : _green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 18),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerDetailScreen(
                              customerId: customer.id,
                            ),
                          ),
                        ).then((_) => reload());
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: () async {
              await showCustomerDialog(context);
              await reload();
            },
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('নতুন ক্রেতা যোগ করুন'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),
      ],
    );
  }
}

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final int customerId;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  Future<void> reload() async {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ক্রেতার হিসাব'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              final customers = await HisabDatabase.instance.customers();
              final matches = customers.where(
                (c) => c.id == widget.customerId,
              );

              if (matches.isEmpty || !mounted) return;
              final customer = matches.first;

              if (value == 'edit') {
                await showCustomerDialog(context, customer: customer);
                await reload();
              }

              if (value == 'pdf') {
                try {
                  await ReportService.shareCustomerPdf(customer);
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PDF তৈরি করা যায়নি: $e')));
                }
              }

              if (value == 'delete') {
                final ok = await confirm(
                  context,
                  'ক্রেতা মুছবেন?',
                  'এই ক্রেতার কোনো লেনদেন থাকলে নিরাপত্তার জন্য মুছে ফেলা যাবে না।',
                );

                if (!ok || !mounted) return;

                try {
                  await HisabDatabase.instance.deleteCustomer(customer.id);
                  if (mounted) Navigator.pop(context);
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().replaceFirst('Bad state: ', ''),
                      ),
                    ),
                  );
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text('ক্রেতার তথ্য সম্পাদনা'),
              ),
              PopupMenuItem(
                value: 'pdf',
                child: Text('সম্পূর্ণ হিসাব PDF ডাউনলোড'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('ক্রেতা মুছুন'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await showEntryDialog(
            context,
            customerId: widget.customerId,
          );
          await reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('লেনদেন যোগ'),
      ),
      body: FutureBuilder<List<Customer>>(
        future: HisabDatabase.instance.customers(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return const Center(child: Text('তথ্য লোড করা যায়নি'));
          }

          final matches = snap.data!.where(
            (c) => c.id == widget.customerId,
          );

          if (matches.isEmpty) {
            return const _EmptyState('ক্রেতা পাওয়া যায়নি', '');
          }

          final customer = matches.first;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (customer.fatherName.isNotEmpty)
                        Text('পিতা: ${customer.fatherName}'),
                      if (customer.phone.isNotEmpty)
                        Text('মোবাইল: ${customer.phone}'),
                      if (customer.address.isNotEmpty)
                        Text('ঠিকানা: ${customer.address}'),
                      const SizedBox(height: 10),
                      Text(
                        'বর্তমান বাকি: ${taka(customer.balance)}',
                        style: TextStyle(
                          fontSize: 20,
                          color: customer.balance > 0 ? _red : _green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'লেনদেনের বিবরণ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<LedgerEntry>>(
                future: HisabDatabase.instance.entries(
                  customerId: customer.id,
                ),
                builder: (context, tx) {
                  if (tx.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (tx.hasError) {
                    return const Text('লেনদেন লোড করা যায়নি');
                  }

                  if (tx.data!.isEmpty) {
                    return const _EmptyState(
                      'লেনদেন নেই',
                      'এই ক্রেতার কোনো লেনদেন যোগ করা হয়নি।',
                    );
                  }

                  return Column(
                    children: tx.data!
                        .map((entry) => _EntryTile(entry: entry))
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class AreasScreen extends StatefulWidget {
  const AreasScreen({super.key});

  @override
  State<AreasScreen> createState() => _AreasScreenState();
}

class _AreasScreenState extends State<AreasScreen> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Area>>(
      future: HisabDatabase.instance.areas(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return const Center(child: Text('এলাকার তথ্য লোড করা যায়নি'));
        }

        final areas = snap.data!;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FilledButton.icon(
              onPressed: () {
                showAreaDialog(context).then((_) {
                  if (mounted) setState(() {});
                });
              },
              icon: const Icon(Icons.add_location_alt),
              label: const Text('নতুন এলাকা যোগ করুন'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 18),
            if (areas.isEmpty)
              const _EmptyState(
                'এখনো এলাকা যোগ করা হয়নি',
                'গ্রাহকদের এলাকা অনুযায়ী সাজাতে এলাকা যোগ করুন।',
              ),
            ...areas.map(
              (area) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE4F3EC),
                      child: Icon(
                        Icons.location_on_outlined,
                        color: _green,
                      ),
                    ),
                    title: Text(
                      area.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'ক্রেতা: ${bnNumber(area.customerCount)} জন',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'edit') {
                          await showAreaDialog(context, area: area);
                        }

                        if (value == 'delete') {
                          final ok = await confirm(
                            context,
                            'এলাকা মুছবেন?',
                            'এলাকার গ্রাহকেরা এলাকা ছাড়া থাকবে।',
                          );

                          if (ok) {
                            await HisabDatabase.instance.deleteArea(area.id);
                          }
                        }

                        if (mounted) setState(() {});
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('সম্পাদনা'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('মুছুন'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String filter = 'all';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('সব')),
              ButtonSegment(value: 'payment', label: Text('জমা')),
              ButtonSegment(value: 'credit', label: Text('বাকি')),
            ],
            selected: {filter},
            onSelectionChanged: (value) {
              setState(() => filter = value.first);
            },
          ),
        ),
        Expanded(
          child: FutureBuilder<List<LedgerEntry>>(
            future: HisabDatabase.instance.entries(
              type: filter == 'all' ? null : filter,
            ),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snap.hasError) {
                return const Center(child: Text('তথ্য লোড করা যায়নি'));
              }

              if (snap.data!.isEmpty) {
                return const _EmptyState(
                  'লেনদেনের তথ্য নেই',
                  'লেনদেন যোগ করলে এখানে দেখা যাবে।',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: snap.data!.length,
                itemBuilder: (_, i) {
                  return _EntryTile(entry: snap.data![i]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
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

    if (period == 'day') {
      return DateTime(now.year, now.month, now.day);
    }

    if (period == 'week') {
      return now.subtract(const Duration(days: 7));
    }

    return DateTime(now.year, now.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, int>>(
      future: HisabDatabase.instance.collectionTotals(
        start,
        DateTime.now().add(const Duration(days: 1)),
      ),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return const Center(child: Text('রিপোর্ট লোড করা যায়নি'));
        }

        final totals = snap.data!;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(onPressed: () async { try { await ReportService.shareFullPdf(); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PDF তৈরি করা যায়নি: $e'))); } }, icon: const Icon(Icons.picture_as_pdf), label: const Text('সম্পূর্ণ PDF')),
                OutlinedButton.icon(onPressed: () async { try { await ReportService.shareExcel(); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Excel তৈরি করা যায়নি: $e'))); } }, icon: const Icon(Icons.table_view), label: const Text('Excel ডাউনলোড')),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'day', label: Text('আজ')),
                ButtonSegment(value: 'week', label: Text('৭ দিন')),
                ButtonSegment(value: 'month', label: Text('মাস')),
              ],
              selected: {period},
              onSelectionChanged: (value) {
                setState(() => period = value.first);
              },
            ),
            const SizedBox(height: 16),
            _ReportRow('মোট জমা', taka(totals['payment']!), _green),
            const SizedBox(height: 10),
            _ReportRow(
              'মোট বাকিতে বিক্রি',
              taka(totals['credit']!),
              _red,
            ),
            const SizedBox(height: 10),
            const _ReportRow(
              'বর্তমান মোট বাকি',
              'হিসাব ড্যাশবোর্ডে দেখুন',
              Colors.orange,
            ),
          ],
        );
      },
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final shop = TextEditingController();
  final owner = TextEditingController();
  final year = TextEditingController();
  bool loading = true;

  @override
  void initState() {
    super.initState();
    ReportSettings.load().then((settings) {
      if (!mounted) return;
      shop.text = settings.shopName;
      owner.text = settings.ownerName;
      year.text = settings.reportYear;
      setState(() => loading = false);
    });
  }

  @override
  void dispose() {
    shop.dispose(); owner.dispose(); year.dispose(); super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('রিপোর্টের শিরোনাম', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('এই তথ্য PDF ও Excel রিপোর্টে দেখানো হবে।'),
      const SizedBox(height: 16),
      TextField(controller: shop, decoration: const InputDecoration(labelText: 'দোকানের নাম')),
      const SizedBox(height: 12),
      TextField(controller: owner, decoration: const InputDecoration(labelText: 'মালিকের নাম')),
      const SizedBox(height: 12),
      TextField(controller: year, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'রিপোর্টের বছর')),
      const SizedBox(height: 18),
      FilledButton.icon(onPressed: () async {
        if (shop.text.trim().isEmpty || owner.text.trim().isEmpty || year.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সব তথ্য পূরণ করুন।'))); return;
        }
        await ReportSettings.save(shopName: shop.text, ownerName: owner.text, reportYear: year.text);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সেটিংস সংরক্ষণ হয়েছে।')));
      }, icon: const Icon(Icons.save), label: const Text('সংরক্ষণ')),
    ]);
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow(this.title, this.value, this.color);

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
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
        leading: CircleAvatar(
          backgroundColor: payment
              ? const Color(0xFFE4F3EC)
              : const Color(0xFFFBE9E9),
          child: Icon(
            payment ? Icons.south_west : Icons.north_east,
            color: payment ? _green : _red,
          ),
        ),
        title: Text(
          entry.customerName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${payment ? 'জমা' : 'বাকি'} • ${bnDateTime(entry.createdAt)}'
          '${entry.note.isEmpty ? '' : '\n${entry.note}'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '${payment ? '+' : '-'}${taka(entry.amount)}',
          style: TextStyle(
            color: payment ? _green : _red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(this.title, this.subtitle);

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.inbox_outlined,
            size: 44,
            color: Colors.black38,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
        ],
      ),
    );
  }
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String body,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('না'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('হ্যাঁ'),
            ),
          ],
        ),
      ) ??
      false;
}

Future<void> showCustomerDialog(
  BuildContext context, {
  Customer? customer,
}) async {
  final name = TextEditingController(text: customer?.name ?? '');
  final phone = TextEditingController(text: customer?.phone ?? '');
  final father = TextEditingController(text: customer?.fatherName ?? '');
  final address = TextEditingController(text: customer?.address ?? '');
  final opening = TextEditingController(
    text: (customer?.openingDue ?? 0).toString(),
  );

  int? areaId = customer?.areaId;

  try {
    final areas = await HisabDatabase.instance.areas();
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            customer == null ? 'নতুন ক্রেতা' : 'ক্রেতার তথ্য সম্পাদনা',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'ক্রেতার নাম *',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: father,
                  decoration: const InputDecoration(labelText: 'পিতার নাম'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'মোবাইল নম্বর',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: address,
                  decoration: const InputDecoration(labelText: 'ঠিকানা'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int?>(
                  value: areaId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'এলাকা'),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('এলাকা নির্বাচন করুন'),
                    ),
                    ...areas.map(
                      (area) => DropdownMenuItem<int?>(
                        value: area.id,
                        child: Text(area.name),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => areaId = value);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: opening,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'প্রাথমিক বাকি (৳)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('বাতিল'),
            ),
            FilledButton(
              onPressed: () async {
                final due = int.tryParse(opening.text.trim());

                if (name.text.trim().isEmpty || due == null || due < 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('নাম ও প্রাথমিক বাকি সঠিকভাবে লিখুন।'),
                    ),
                  );
                  return;
                }

                try {
                  await HisabDatabase.instance.saveCustomer(
                    id: customer?.id,
                    name: name.text,
                    phone: phone.text,
                    fatherName: father.text,
                    address: address.text,
                    areaId: areaId,
                    openingDue: due,
                  );

                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('সংরক্ষণ করা যায়নি: $e')),
                  );
                }
              },
              child: const Text('সংরক্ষণ'),
            ),
          ],
        ),
      ),
    );
  } finally {
    name.dispose();
    phone.dispose();
    father.dispose();
    address.dispose();
    opening.dispose();
  }
}

Future<void> showAreaDialog(
  BuildContext context, {
  Area? area,
}) async {
  final name = TextEditingController(text: area?.name ?? '');

  try {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(area == null ? 'নতুন এলাকা' : 'এলাকা সম্পাদনা'),
        scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: TextField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'এলাকার নাম'),
        ),
      ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;

              try {
                await HisabDatabase.instance.saveArea(
                  id: area?.id,
                  name: name.text,
                );

                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text('এলাকা সংরক্ষণ করা যায়নি: $e')),
                );
              }
            },
            child: const Text('সংরক্ষণ'),
          ),
        ],
      ),
    );
  } finally {
    name.dispose();
  }
}

Future<void> showEntryDialog(
  BuildContext context, {
  int? customerId,
}) async {
  final amount = TextEditingController();
  final note = TextEditingController();

  String type = 'payment';
  String method = 'নগদ';
  int? selected = customerId;

  try {
    final customers = await HisabDatabase.instance.customers();
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('নতুন লেনদেন'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (customerId == null)
                  DropdownButtonFormField<int>(
                    value: selected,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'ক্রেতা নির্বাচন করুন',
                    ),
                    items: customers
                        .map(
                          (customer) => DropdownMenuItem(
                            value: customer.id,
                            child: Text(customer.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => selected = value);
                    },
                  ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'payment',
                      label: Text('জমা'),
                    ),
                    ButtonSegment(
                      value: 'credit',
                      label: Text('বাকি'),
                    ),
                  ],
                  selected: {type},
                  onSelectionChanged: (value) {
                    setState(() => type = value.first);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amount,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'টাকার পরিমাণ (৳)',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: method,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'পদ্ধতি'),
                  items: const [
                    'নগদ',
                    'বিকাশ',
                    'নগদ/রকেট',
                    'ব্যাংক',
                    'অন্যান্য',
                  ]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => method = value ?? 'নগদ');
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: note,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'মন্তব্য (ঐচ্ছিক)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('বাতিল'),
            ),
            FilledButton(
              onPressed: () async {
                final value = int.tryParse(amount.text.trim());

                if (selected == null || value == null || value <= 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('ক্রেতা ও টাকার পরিমাণ সঠিকভাবে দিন।'),
                    ),
                  );
                  return;
                }

                try {
                  await HisabDatabase.instance.addEntry(
                    customerId: selected!,
                    type: type,
                    amount: value,
                    note: note.text,
                    method: method,
                  );

                  if (ctx.mounted) Navigator.pop(ctx);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('লেনদেন সংরক্ষণ হয়েছে'),
                      ),
                    );
                  }
                } catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().replaceFirst('Bad state: ', ''),
                      ),
                    ),
                  );
                }
              },
              child: const Text('সংরক্ষণ'),
            ),
          ],
        ),
      ),
    );
  } finally {
    amount.dispose();
    note.dispose();
  }
}
