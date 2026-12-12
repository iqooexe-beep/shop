
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:excel_plus/excel_plus.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_multilingual/pdf_multilingual.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'database.dart';
import 'formatters.dart';
import 'models.dart';
import 'settings_service.dart';

class ReportService {
  static Future<Uint8List> _makePdf({Customer? customer}) async {
    final db = HisabDatabase.instance;
    final settings = await ReportSettings.load();
    final summary = await db.summary();

    final customers = customer == null
        ? await db.customers()
        : <Customer>[customer];

    final entries = customer == null
        ? await db.entries(type: 'payment')
        : await db.entries(customerId: customer.id);

    final fontData =
        await rootBundle.load('assets/fonts/NotoSansBengali.ttf');
    final bengali = MultilingualFont(fontData);

    final boldData =
        await rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf');
    final bengaliBold = MultilingualFont(boldData);

    final document = pw.Document(
      theme: MultilingualTheme.withFonts(
        base: bengali,
        bold: bengaliBold,
      ),
    );

    // First page: Dashboard summary.
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(34),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Center(
              child: pw.Text(
                'ড্যাশবোর্ড সারসংক্ষেপ',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                settings.shopName,
                style: const pw.TextStyle(fontSize: 17),
              ),
            ),
            pw.Center(
              child: pw.Text('প্রোঃ ${settings.ownerName}'),
            ),
            pw.SizedBox(height: 28),
            _pdfSummaryRow(
              'মোট ক্রেতা',
              bnNumber(summary['customers'] ?? 0),
            ),
            _pdfSummaryRow(
              'মোট এলাকা',
              bnNumber(summary['areas'] ?? 0),
            ),
            _pdfSummaryRow(
              'মোট বাকি',
              bnNumber(taka(summary['due'] ?? 0)),
            ),
            _pdfSummaryRow(
              'সর্বমোট জমা',
              bnNumber(taka(summary['paid'] ?? 0)),
            ),
            _pdfSummaryRow(
              'বাকিতে বিক্রি',
              bnNumber(taka(summary['credit'] ?? 0)),
            ),
            _pdfSummaryRow(
              'মোট লেনদেন',
              bnNumber(summary['transactions'] ?? 0),
            ),
            pw.SizedBox(height: 20),
            if (customer != null) ...[
              pw.Text(
                'গ্রাহক: ${customer.name}',
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text('পিতা: ${customer.fatherName}'),
              pw.Text('ঠিকানা: ${customer.address}'),
              pw.Text('মোবাইল: ${customer.phone}'),
              pw.Text(
                'বর্তমান বাকি: ${bnNumber(taka(customer.balance))}',
              ),
            ] else ...[
              pw.Text(
                'গ্রাহক সংখ্যা: ${bnNumber(customers.length)}',
              ),
            ],
            pw.Spacer(),
            pw.Text(
              'প্রস্তুতের তারিখ: ${bnDateTime(DateTime.now())}',
              textAlign: pw.TextAlign.right,
            ),
          ],
        ),
      ),
    );

    // Prepare individual transaction rows.
    final rows = <List<String>>[];

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];

      Customer? rowCustomer;

      for (final item in customers) {
        if (item.id == entry.customerId) {
          rowCustomer = item;
          break;
        }
      }

      final nameParts = <String>[
        entry.customerName,
        if (rowCustomer?.fatherName.isNotEmpty ?? false)
          'পিতা: ${rowCustomer!.fatherName}',
        if (rowCustomer?.address.isNotEmpty ?? false)
          rowCustomer!.address,
      ];

      rows.add([
        bnNumber(i + 1),
        nameParts.join('\n'),
        bnNumber(taka(entry.amount)),
        customer == null
            ? bnDateTime(entry.createdAt)
            : '${entry.type == 'payment' ? 'জমা' : 'বাকি'} • '
                '${bnDateTime(entry.createdAt)}',
      ]);
    }

    // Following pages: Individual transaction details.
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 32),
        header: (context) => pw.Column(
          children: [
            pw.Text(
              'শুভালখাতা ${bnNumber(settings.reportYear)}',
              style: pw.TextStyle(
                fontSize: 19,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              settings.shopName,
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text('প্রোঃ ${settings.ownerName}'),
            pw.SizedBox(height: 10),
          ],
        ),
        build: (context) => [
          pw.TableHelper.fromTextArray(
            headers: const [
              'ক্রমিক নং',
              'নাম',
              'জমা',
              'মন্তব্য',
            ],
            data: rows,
            border: pw.TableBorder.all(width: 0.7),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor(0.90, 0.94, 0.91),
            ),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignment: pw.Alignment.center,
            headerAlignment: pw.Alignment.center,
            columnWidths: {
              0: const pw.FixedColumnWidth(48),
              1: const pw.FlexColumnWidth(2.4),
              2: const pw.FixedColumnWidth(70),
              3: const pw.FlexColumnWidth(1.5),
            },
          ),
          if (rows.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Center(
                child: pw.Text('কোনো লেনদেনের তথ্য নেই'),
              ),
            ),
        ],
      ),
    );

    return document.save();
  }

  static pw.Widget _pdfSummaryRow(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(
        vertical: 9,
        horizontal: 12,
      ),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(
            width: 0.5,
            color: PdfColor(0.75, 0.75, 0.75),
          ),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Share the complete shop report as PDF.
  static Future<void> shareFullPdf() async {
    final bytes = await _makePdf();

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'shubhalokha-report.pdf',
    );
  }

  // Share an individual customer's ledger as PDF.
  static Future<void> shareCustomerPdf(Customer customer) async {
    final bytes = await _makePdf(customer: customer);

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'customer-${customer.id}-ledger.pdf',
    );
  }

  // Create and share the Excel transaction report.
  static Future<void> shareExcel() async {
    final db = HisabDatabase.instance;
    final settings = await ReportSettings.load();

    final customers = await db.customers();
    final entries = await db.entries();

    final excel = Excel.createExcel();
    final sheet = excel['লেনদেন'];

    sheet.appendRow([
      TextCellValue('ক্রমিক নং'),
      TextCellValue('নাম'),
      TextCellValue('পিতার নাম'),
      TextCellValue('ঠিকানা'),
      TextCellValue('ধরন'),
      TextCellValue('জমা/বাকি'),
      TextCellValue('তারিখ ও সময়'),
      TextCellValue('মন্তব্য'),
    ]);

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#087A4B'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
    );

    for (var col = 0; col < 8; col++) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: col,
              rowIndex: 0,
            ),
          )
          .cellStyle = headerStyle;
    }

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];

      Customer? customer;

      for (final item in customers) {
        if (item.id == entry.customerId) {
          customer = item;
          break;
        }
      }

      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue(entry.customerName),
        TextCellValue(customer?.fatherName ?? ''),
        TextCellValue(customer?.address ?? ''),
        TextCellValue(
          entry.type == 'payment' ? 'জমা' : 'বাকি',
        ),
        IntCellValue(entry.amount),
        TextCellValue(bnDateTime(entry.createdAt)),
        TextCellValue(entry.note),
      ]);
    }

    // Summary worksheet.
    final summarySheet = excel['সারসংক্ষেপ'];

    summarySheet.appendRow([
      TextCellValue(
        'শুভালখাতা ${bnNumber(settings.reportYear)}',
      ),
    ]);

    summarySheet.appendRow([
      TextCellValue(settings.shopName),
    ]);

    summarySheet.appendRow([
      TextCellValue('প্রোঃ ${settings.ownerName}'),
    ]);

    final totals = await db.summary();

    final summaryRows = [
      ['মোট ক্রেতা', totals['customers'] ?? 0],
      ['মোট এলাকা', totals['areas'] ?? 0],
      ['মোট বাকি', totals['due'] ?? 0],
      ['সর্বমোট জমা', totals['paid'] ?? 0],
    ];

    for (final item in summaryRows) {
      summarySheet.appendRow([
        TextCellValue(item[0] as String),
        IntCellValue(item[1] as int),
      ]);
    }

    final bytes = excel.save();

    if (bytes == null) {
      throw StateError('Excel ফাইল তৈরি করা যায়নি।');
    }

    await Share.shareXFiles([
      XFile.fromData(
        Uint8List.fromList(bytes),
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        name: 'dokaner-hisab.xlsx',
      ),
    ]);
  }
}
