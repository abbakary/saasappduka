import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../widgets/kpi_card.dart';
import '../../services/pdf_export_service.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class ReportPreviewScreen extends StatelessWidget {
  final Map<String, dynamic> reportData;
  final String title;
  final String? role;

  const ReportPreviewScreen({
    super.key,
    required this.reportData,
    this.title = 'Hakiki Ripoti ya Leo',
    this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
            onPressed: () {
              final company = context.read<AuthProvider>().company;
              PdfExportService.exportDocument(
                title: 'DAILY REPORT',
                documentNumber: 'REP-${DateTime.now().millisecondsSinceEpoch}',
                date: DateTime.now().toString().split(' ')[0],
                company: {
                  'name': company?.name ?? 'DUKA-SALES',
                  'address': company?.address ?? 'Tanzania',
                  'logo': company?.logo,
                },
                client: {
                  'name': 'Business Owner', 
                  'phone': 'Cashier: ${reportData['cashier_name'] ?? 'N/A'}'
                },
                items: [
                  {'name': 'Total Sales', 'quantity': reportData['sales_count'] ?? 0, 'price': reportData['total_sales'] ?? 0, 'total': reportData['total_sales'] ?? 0},
                  if (role != 'cashier') ...[
                    {'name': 'Gross Profit', 'quantity': 1, 'price': reportData['total_profit'] ?? 0, 'total': reportData['total_profit'] ?? 0},
                    {'name': 'Net Profit', 'quantity': 1, 'price': reportData['net_profit'] ?? 0, 'total': reportData['net_profit'] ?? 0},
                    {'name': 'Total Expenses', 'quantity': 1, 'price': reportData['total_expenses'] ?? 0, 'total': reportData['total_expenses'] ?? 0},
                  ],
                  {'name': 'Top Item: ${reportData['top_product'] ?? 'N/A'}', 'quantity': reportData['items_count'] ?? 0, 'price': 0, 'total': 0},
                ],
                subtotal: (reportData['subtotal'] ?? reportData['total_sales'] ?? 0).toDouble(),
                tax: (reportData['tax_amount'] ?? 0).toDouble(),
                discount: (reportData['discount_amount'] ?? 0).toDouble(),
                total: (reportData['total_sales'] ?? 0).toDouble(),
                type: 'DAILY SUMMARY',
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSummaryGrid(),
            const SizedBox(height: 24),
            _buildSectionTitle('Mchanganuo wa Malipo'),
            _buildPaymentMethods(),
            const SizedBox(height: 24),
            _buildSectionTitle('Vipengele Vingine'),
            _buildAdditionalStats(),
            const SizedBox(height: 40),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.assessment_rounded, color: Colors.white, size: 48),
          const SizedBox(height: 16),
          const Text(
            'Ripoti ya Mauzo',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(
            DateTime.now().toString().split(' ')[0],
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildSummaryGrid() {
    final isCashier = role == 'cashier';
    final cards = <Widget>[
      _buildStatItem(
        isCashier ? 'Jumla ya Mauzo Yangu' : 'Jumla ya Mauzo',
        reportData['total_sales'] ?? 0,
        Icons.trending_up,
        Colors.green,
        subtitle: 'Mauzo',
      ),
      if (!isCashier) ...[
        _buildStatItem('Faida Ghafi', reportData['total_profit'] ?? 0, Icons.auto_graph, Colors.teal, subtitle: 'Profit'),
        _buildStatItem('Faida Halisi', reportData['net_profit'] ?? 0, Icons.account_balance_wallet, Colors.indigo, subtitle: 'Net'),
        _buildStatItem('Matumizi', reportData['total_expenses'] ?? 0, Icons.trending_down, Colors.red, subtitle: 'Expenses'),
      ],
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = 12.0;
        final crossAxisCount = isCashier ? 1 : (constraints.maxWidth >= 680 ? 3 : 2);
        final cardWidth = (constraints.maxWidth - (spacing * (crossAxisCount - 1))) / crossAxisCount;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((card) => SizedBox(width: cardWidth, child: card))
              .toList(),
        );
      },
    );
  }

  Widget _buildStatItem(String label, dynamic value, IconData icon, Color color, {String? subtitle}) {
    return KpiCard(
      title: label,
      value: CurrencyFormatter.formatShort(value),
      icon: icon,
      accentColor: color,
      subtitle: subtitle,
      height: 118,
      padding: const EdgeInsets.all(12),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
      ),
    );
  }

  Widget _buildPaymentMethods() {
    final methods = reportData['payment_methods'] as Map<String, dynamic>? ?? {};
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: methods.entries.map((e) {
          return ListTile(
            leading: _getPaymentIcon(e.key),
            title: Text(e.key.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            trailing: Text(
              CurrencyFormatter.format(e.value),
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _getPaymentIcon(String method) {
    IconData icon;
    Color color;
    switch (method.toLowerCase()) {
      case 'cash': icon = Icons.money; color = Colors.green; break;
      case 'mpesa': 
      case 'tigo_pesa':
      case 'airtel_money': icon = Icons.phone_android; color = Colors.red; break;
      case 'bank': icon = Icons.account_balance; color = Colors.blue; break;
      default: icon = Icons.payment; color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildAdditionalStats() {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          _buildDetailRow('Subtotal', CurrencyFormatter.format(reportData['subtotal'] ?? 0)),
          _buildDetailRow('Kodi (VAT)', CurrencyFormatter.format(reportData['tax_amount'] ?? 0)),
          _buildDetailRow('Punguzo (Discount)', CurrencyFormatter.format(reportData['discount_amount'] ?? 0)),
          _buildDetailRow('Mhudumu (Cashier)', reportData['cashier_name'] ?? 'N/A'),
          const Divider(indent: 16, endIndent: 16),
          _buildDetailRow('Idadi ya Mauzo', reportData['sales_count']?.toString() ?? '0'),
          _buildDetailRow('Bidhaa Zilizouzwa', reportData['items_count']?.toString() ?? '0'),
          _buildDetailRow('Bidhaa Iliyouzwa Sana', reportData['top_product'] ?? 'N/A'),
          _buildDetailRow('Mteja Mkubwa', reportData['top_customer'] ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Text(
        'Ripoti hii inazalishwa kiotomatiki na mfumo wa DUKA-SALES',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.onSurfaceSubtle.withOpacity(0.5), fontSize: 11, fontStyle: FontStyle.italic),
      ),
    );
  }
}
