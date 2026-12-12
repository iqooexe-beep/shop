import 'package:shared_preferences/shared_preferences.dart';

class ReportSettings {
  const ReportSettings({
    this.shopName = 'দোকানের হিসাব',
    this.ownerName = 'মালিকের নাম',
    this.reportYear = '২০২৬',
  });

  final String shopName;
  final String ownerName;
  final String reportYear;

  static const _shopKey = 'report_shop_name';
  static const _ownerKey = 'report_owner_name';
  static const _yearKey = 'report_year';

  static Future<ReportSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ReportSettings(
      shopName: prefs.getString(_shopKey) ?? 'দোকানের হিসাব',
      ownerName: prefs.getString(_ownerKey) ?? 'মালিকের নাম',
      reportYear: prefs.getString(_yearKey) ?? '২০২৬',
    );
  }

  static Future<void> save({
    required String shopName,
    required String ownerName,
    required String reportYear,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_shopKey, shopName.trim());
    await prefs.setString(_ownerKey, ownerName.trim());
    await prefs.setString(_yearKey, reportYear.trim());
  }
}
