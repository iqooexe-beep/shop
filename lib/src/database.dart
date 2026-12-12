import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'models.dart';

class HisabDatabase {
  HisabDatabase._();
  static final HisabDatabase instance = HisabDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'dokaner_hisab.db'),
      version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE areas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');
        await db.execute('''
          CREATE TABLE customers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL DEFAULT '',
            father_name TEXT NOT NULL DEFAULT '',
            address TEXT NOT NULL DEFAULT '',
            area_id INTEGER,
            opening_due INTEGER NOT NULL DEFAULT 0 CHECK(opening_due >= 0),
            created_at TEXT NOT NULL,
            FOREIGN KEY(area_id) REFERENCES areas(id) ON DELETE SET NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE ledger(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_id INTEGER NOT NULL,
            type TEXT NOT NULL CHECK(type IN ('credit','payment')),
            amount INTEGER NOT NULL CHECK(amount > 0),
            note TEXT NOT NULL DEFAULT '',
            method TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL,
            FOREIGN KEY(customer_id) REFERENCES customers(id) ON DELETE RESTRICT
          )
        ''');
        await db.execute('CREATE INDEX idx_ledger_customer_date ON ledger(customer_id, created_at)');
        await db.execute('CREATE INDEX idx_ledger_date ON ledger(created_at)');
      },
    );
    return _db!;
  }

  Future<List<Customer>> customers({String query = '', int? areaId}) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];
    if (query.trim().isNotEmpty) {
      where.add('(c.name LIKE ? OR c.phone LIKE ? OR c.address LIKE ?)');
      final q = '%${query.trim()}%';
      args.addAll([q, q, q]);
    }
    if (areaId != null) {
      where.add('c.area_id = ?');
      args.add(areaId);
    }
    final rows = await db.rawQuery('''
      SELECT c.*, COALESCE(a.name, '') area_name,
      c.opening_due + COALESCE(SUM(CASE WHEN l.type='credit' THEN l.amount ELSE -l.amount END),0) balance
      FROM customers c LEFT JOIN areas a ON a.id=c.area_id
      LEFT JOIN ledger l ON l.customer_id=c.id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      GROUP BY c.id ORDER BY c.created_at DESC, c.id DESC
    ''', args);
    return rows.map(Customer.fromMap).toList();
  }

  Future<int> saveCustomer({
    int? id, required String name, required String phone,
    required String fatherName, required String address,
    int? areaId, required int openingDue,
  }) async {
    final db = await database;
    final values = {
      'name': name.trim(), 'phone': phone.trim(),
      'father_name': fatherName.trim(), 'address': address.trim(),
      'area_id': areaId, 'opening_due': openingDue,
    };
    if (id == null) {
      return db.insert('customers', {...values, 'created_at': DateTime.now().toIso8601String()});
    }
    await db.update('customers', values, where: 'id=?', whereArgs: [id]);
    return id;
  }

  Future<void> deleteCustomer(int id) async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM ledger WHERE customer_id=?', [id],
    )) ?? 0;
    if (count > 0) throw StateError('এই গ্রাহকের লেনদেন আছে। ইতিহাসসহ গ্রাহক মুছে ফেলা যাবে না।');
    await db.delete('customers', where: 'id=?', whereArgs: [id]);
  }

  Future<List<Area>> areas() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT a.id, a.name, COUNT(c.id) customer_count
      FROM areas a LEFT JOIN customers c ON c.area_id=a.id
      GROUP BY a.id ORDER BY a.name
    ''');
    return rows.map((r) => Area(
      id: r['id'] as int, name: r['name'] as String,
      customerCount: r['customer_count'] as int,
    )).toList();
  }

  Future<int> saveArea({int? id, required String name}) async {
    final db = await database;
    if (id == null) return db.insert('areas', {'name': name.trim()});
    await db.update('areas', {'name': name.trim()}, where: 'id=?', whereArgs: [id]);
    return id;
  }

  Future<void> deleteArea(int id) async {
    final db = await database;
    await db.delete('areas', where: 'id=?', whereArgs: [id]);
  }

  Future<void> addEntry({
    required int customerId, required String type, required int amount,
    required String note, required String method, DateTime? date,
  }) async {
    if (amount <= 0) throw ArgumentError('টাকার পরিমাণ শূন্যের বেশি হতে হবে।');
    if (type != 'credit' && type != 'payment') throw ArgumentError('লেনদেনের ধরন সঠিক নয়।');
    final db = await database;
    await db.transaction((txn) async {
      final rows = await txn.rawQuery('''
        SELECT c.opening_due + COALESCE(SUM(CASE WHEN l.type='credit' THEN l.amount ELSE -l.amount END),0) balance
        FROM customers c LEFT JOIN ledger l ON l.customer_id=c.id
        WHERE c.id=? GROUP BY c.id
      ''', [customerId]);
      if (rows.isEmpty) throw StateError('গ্রাহক পাওয়া যায়নি।');
      final balance = rows.first['balance'] as int;
      if (type == 'payment' && amount > balance) {
        throw StateError('জমার পরিমাণ বকির চেয়ে বেশি হতে পারবে না।');
      }
      await txn.insert('ledger', {
        'customer_id': customerId, 'type': type, 'amount': amount,
        'note': note.trim(), 'method': method,
        'created_at': (date ?? DateTime.now()).toIso8601String(),
      });
    });
  }

  Future<List<LedgerEntry>> entries({int? customerId, String? type}) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];
    if (customerId != null) { where.add('l.customer_id=?'); args.add(customerId); }
    if (type != null) { where.add('l.type=?'); args.add(type); }
    final rows = await db.rawQuery('''
      SELECT l.*, c.name customer_name FROM ledger l
      JOIN customers c ON c.id=l.customer_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY l.created_at DESC, l.id DESC
    ''', args);
    return rows.map(LedgerEntry.fromMap).toList();
  }

  Future<Map<String, int>> summary() async {
    final db = await database;
    final customers = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM customers')) ?? 0;
    final areas = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM areas')) ?? 0;
    final due = Sqflite.firstIntValue(await db.rawQuery('''
      SELECT COALESCE(SUM(c.opening_due + COALESCE(x.balance,0)),0) FROM customers c
      LEFT JOIN (SELECT customer_id, SUM(CASE WHEN type='credit' THEN amount ELSE -amount END) balance
      FROM ledger GROUP BY customer_id) x ON x.customer_id=c.id
    ''')) ?? 0;
    final credit = Sqflite.firstIntValue(await db.rawQuery("SELECT COALESCE(SUM(amount),0) FROM ledger WHERE type='credit'")) ?? 0;
    final paid = Sqflite.firstIntValue(await db.rawQuery("SELECT COALESCE(SUM(amount),0) FROM ledger WHERE type='payment'")) ?? 0;
    final tx = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ledger')) ?? 0;
    final settled = Sqflite.firstIntValue(await db.rawQuery('''
      SELECT COUNT(*) FROM customers c LEFT JOIN
      (SELECT customer_id, SUM(CASE WHEN type='credit' THEN amount ELSE -amount END) balance FROM ledger GROUP BY customer_id) x
      ON x.customer_id=c.id WHERE c.opening_due + COALESCE(x.balance,0)=0
    ''')) ?? 0;
    return {'customers': customers, 'areas': areas, 'due': due, 'credit': credit, 'paid': paid, 'transactions': tx, 'settled': settled};
  }

  Future<Map<String, int>> collectionTotals(DateTime from, DateTime to) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT type, COALESCE(SUM(amount),0) total FROM ledger
      WHERE created_at >= ? AND created_at < ? GROUP BY type
    ''', [from.toIso8601String(), to.toIso8601String()]);
    final result = {'credit': 0, 'payment': 0};
    for (final row in rows) {
      result[row['type'] as String] = row['total'] as int;
    }
    return result;
  }
}
