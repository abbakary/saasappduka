import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/document_items.dart';
import '../../utils/theme.dart';

class DocumentPreview extends StatelessWidget {
  final String title;
  final String documentNumber;
  final String date;
  final Map<String, dynamic> company;
  final Map<String, dynamic>? client; // Customer or Supplier
  final List<dynamic> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final String type; // 'INVOICE', 'QUOTATION', 'DELIVERY NOTE', etc.

  const DocumentPreview({
    super.key,
    required this.title,
    required this.documentNumber,
    required this.date,
    required this.company,
    this.client,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.of(context).size.width - 48;
        return Container(
          width: maxWidth,
          constraints: BoxConstraints(maxWidth: maxWidth),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
          // Header Accent (Similar to Next.js)
          Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 150,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(100),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCompanyLogo(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            company['name'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppTheme.primaryColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            company['physical_address'] ?? company['address'] ?? '',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.onSurfaceSubtle,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                          Text(
                            'Ph: ${company['phone'] ?? '-'} | Em: ${company['email'] ?? '-'}',
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppTheme.onSurfaceSubtle,
                            ),
                          ),
                          // Enhanced company details - conditional display
                          if (company['vrn_no'] != null || company['tin_no'] != null || company['tin_id'] != null)
                            Text(
                              [
                                if (company['vrn_no'] != null) 'VRN: ${company['vrn_no']}',
                                if (company['tin_no'] != null || company['tin_id'] != null) 'TIN: ${company['tin_no'] ?? company['tin_id']}',
                              ].join(' | '),
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppTheme.onSurfaceSubtle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type == 'PURCHASE' ? 'Kutoka kwa:' : 'Kwa Mteja:',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        client?['business_name'] ?? client?['name'] ?? 'Mteja wa Kawaida',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (client?['physical_address'] != null || client?['address'] != null)
                        Text(
                          client?['physical_address'] ?? client?['address'] ?? '',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.onSurfaceSubtle,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (client?['phone'] != null || client?['phone_no'] != null)
                        Text(
                          'Phone: ${client?['phone'] ?? client?['phone_no']}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.onSurfaceSubtle,
                          ),
                        ),
                      if (client?['email'] != null)
                        Text(
                          'Email: ${client?['email']}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.onSurfaceSubtle,
                          ),
                        ),
                      if (client?['vrn_no'] != null || client?['tax_id'] != null || client?['taxId'] != null || client?['tin_no'] != null)
                        Text(
                          [
                            if (client?['vrn_no'] != null) 'VRN: ${client?['vrn_no']}',
                            if (client?['tax_id'] != null || client?['taxId'] != null || client?['tin_no'] != null) 'TIN: ${client?['tax_id'] ?? client?['taxId'] ?? client?['tin_no']}',
                          ].join(' | '),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.onSurfaceSubtle,
                          ),
                        ),
                      if (client?['website'] != null)
                        Text(
                          'Website: ${client?['website']}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.onSurfaceSubtle,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          type,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.backgroundColor,
                          ),
                        ),
                      ),
                      Text(
                        'Namba: $documentNumber',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Tarehe: $date',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.onSurfaceSubtle,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Table Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 520),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(
                            width: 220,
                            child: Text(
                              'Maelezo',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 90,
                            child: Text(
                              'Bei',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: Text(
                              'Idadi',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: Text(
                              'Jumla',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Items
                    ...items.map(
                      (raw) {
                        final item = DocumentItems.normalizeForPreviewRow(raw);
                        final unit = item['unit']?.toString() ?? '';
                        final qtyLabel = unit.isNotEmpty
                            ? '${item['quantity']} $unit'
                            : '${item['quantity']}';
                        return Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.grey.withOpacity(0.1),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 220,
                              child: Text(
                                item['name']?.toString() ?? item['productName']?.toString() ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.onSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: Text(
                                CurrencyFormatter.format(item['price']),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: Text(
                                qtyLabel,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 110,
                              child: Text(
                                CurrencyFormatter.format(item['total']),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Totals
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'JUMLA YA KULIPA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.onSurfaceSubtle,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: Column(
                    children: [
                      _buildTotalRow('Subtotal', subtotal),
                      _buildTotalRow('Kodi', tax),
                      _buildTotalRow('Punguzo', discount),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'JUMLA',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(total),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (company['bank_details'] != null && (company['bank_details'] as List).isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'MAALUMU YA MALIPO (Payment Info)',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: (company['bank_details'] as List).map((bank) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bank['bank_name'] ?? 'Bank',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.onSurface,
                                ),
                              ),
                              Text(
                                'Acc: ${bank['account_number'] ?? '-'}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.onSurfaceSubtle,
                                ),
                              ),
                              Text(
                                'Name: ${bank['account_name'] ?? '-'}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.onSurfaceSubtle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (bank['mobile_money_number'] != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Mobile Money',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.secondaryColor,
                                ),
                              ),
                              Text(
                                bank['mobile_money_number'],
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.onSurfaceSubtle,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'Asante kwa kufanya biashara nasi! Hii ni hati ya kielektroniki.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontStyle: FontStyle.italic,
                color: AppTheme.onSurfaceSubtle,
              ),
            ),
          ),

          const SizedBox(height: 48),
        ],
      ),
    );
      },
    );
  }

  Widget _buildTotalRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(
            CurrencyFormatter.format(amount),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyLogo() {
    final logoUrl = AppConstants.getFullImageUrl(company['logo']);
    final companyName = (company['name'] ?? 'S')[0].toString().toUpperCase();

    if (logoUrl.isEmpty) {
      return _buildLogoFallback(companyName);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        logoUrl,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _buildLogoFallback(companyName),
      ),
    );
  }

  Widget _buildLogoFallback(String initial) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
