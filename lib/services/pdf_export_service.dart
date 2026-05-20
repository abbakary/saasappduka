import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../utils/currency_formatter.dart';
import '../utils/document_items.dart';

class PdfExportService {
  static const PdfColor primaryColor = PdfColor.fromInt(0xFFFF6B2C); // Vibrant Orange
  static const PdfColor secondaryColor = PdfColor.fromInt(0xFF00A99D); // Teal/Cyan
  static const PdfColor accentColor = PdfColor.fromInt(0xFFFF9F66); // Lighter Orange
  static const PdfColor bgColor = PdfColor.fromInt(0xFFF1F5F9); // Very Light Grey/Blue
  static const PdfColor textColor = PdfColor.fromInt(0xFF1E293B); // Dark Blue/Grey
  static const PdfColor lightTextColor = PdfColor.fromInt(0xFF64748B); // Muted Blue/Grey

  static Future<void> exportDocument({
    required String title,
    required String documentNumber,
    required String date,
    required Map<String, dynamic> company,
    required Map<String, dynamic>? client,
    required List<dynamic> items,
    required double subtotal,
    required double tax,
    required double discount,
    required double total,
    required String type,
  }) async {
    final pdf = pw.Document();

    final normalizedItems = items.map((i) => DocumentItems.normalizeForPreviewRow(i)).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            _buildHeader(company, title, type),
            pw.SizedBox(height: 32),
            _buildInfoSection(documentNumber, date, client, type),
            pw.SizedBox(height: 24),
            _buildItemsTable(normalizedItems),
            pw.SizedBox(height: 24),
            _buildTotals(subtotal, tax, discount, total),
            pw.SizedBox(height: 48),
            _buildFooter(),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${type}_$documentNumber.pdf',
    );
  }

  static pw.Widget _buildHeader(Map<String, dynamic> company, String title, String type) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              company['name']?.toString().toUpperCase() ?? 'DUKA-SALES',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              company['address']?.toString() ?? '',
              style: const pw.TextStyle(fontSize: 10, color: lightTextColor),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              type,
              style: pw.TextStyle(
                fontSize: 28,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),
            pw.Text(
              'DUKA-SALES SYSTEM',
              style: const pw.TextStyle(fontSize: 8, color: lightTextColor),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildInfoSection(String docNum, String date, Map<String, dynamic>? client, String type) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              type == 'PURCHASE' ? 'KUTOKA KWA:' : 'KWA MTEJA:',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: primaryColor),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              client?['name']?.toString() ?? 'Mteja wa Kawaida',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              client?['phone']?.toString() ?? '',
              style: const pw.TextStyle(fontSize: 10, color: lightTextColor),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            _infoRow('Namba:', docNum),
            _infoRow('Tarehe:', date),
          ],
        ),
      ],
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(width: 8),
          pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  static pw.Widget _buildItemsTable(List<Map<String, dynamic>> items) {
    return pw.Table(
      border: null,
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1.2),
      },
      children: [
        // Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(
            color: primaryColor,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          children: [
            _tableHeaderCell('Maelezo'),
            _tableHeaderCell('Bei', align: pw.TextAlign.center),
            _tableHeaderCell('Idadi', align: pw.TextAlign.center),
            _tableHeaderCell('Jumla', align: pw.TextAlign.right),
          ],
        ),
        // Rows
        ...items.map((item) {
          final isEven = items.indexOf(item) % 2 == 0;
          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color: isEven ? PdfColors.white : PdfColors.grey100,
            ),
            children: [
              _tableCell(item['name']?.toString() ?? ''),
              _tableCell(CurrencyFormatter.format(item['price']), align: pw.TextAlign.center),
              _tableCell('${item['quantity']} ${item['unit'] ?? ''}', align: pw.TextAlign.center),
              _tableCell(CurrencyFormatter.format(item['total']), align: pw.TextAlign.right, bold: true),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _tableHeaderCell(String text, {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
      ),
    );
  }

  static pw.Widget _tableCell(String text, {pw.TextAlign align = pw.TextAlign.left, bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: textColor,
        ),
      ),
    );
  }

  static pw.Widget _buildTotals(double subtotal, double tax, double discount, double total) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'JUMLA YA KULIPA:',
              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: lightTextColor),
            ),
            pw.Text(
              CurrencyFormatter.format(total),
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: primaryColor),
            ),
          ],
        ),
        pw.Container(
          width: 180,
          child: pw.Column(
            children: [
              _totalRow('Subtotal', subtotal),
              _totalRow('Kodi', tax),
              _totalRow('Punguzo', discount),
              pw.Divider(color: PdfColors.grey300),
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                decoration: const pw.BoxDecoration(
                  color: primaryColor,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('JUMLA KUU', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    pw.Text(CurrencyFormatter.format(total), style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _totalRow(String label, double amount) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9, color: lightTextColor)),
          pw.Text(CurrencyFormatter.format(amount), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey300),
        pw.SizedBox(height: 8),
        pw.Center(
          child: pw.Text(
            'Ripoti hii inazalishwa kiotomatiki na mfumo wa DUKA-SALES',
            style: const pw.TextStyle(fontSize: 8, color: lightTextColor, fontStyle: pw.FontStyle.italic),
          ),
        ),
      ],
    );
  }
}
