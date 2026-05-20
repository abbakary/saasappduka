import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/pos_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/financial_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/document_preview.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../widgets/kpi_card.dart';
import '../dashboard/main_wrapper.dart';
import '../financial/financial_screen.dart';
import '../inventory/stock_screen.dart';
import '../../services/pdf_export_service.dart';

import '../../models/transaction.dart' as model;

class SalesHistoryScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const SalesHistoryScreen({super.key, this.isInsideWrapper = false});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Zote';
  bool _isPreviewOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      final cashierId = user?.role == 'cashier' ? user?.id : null;
      
      context.read<POSProvider>().fetchSales(cashierId: cashierId);
      context.read<FinancialProvider>().fetchOverview(period: 'this_month');
      context.read<InventoryProvider>().fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSummaryCards() {
    final role = context.read<AuthProvider>().user?.role;
    final isCashier = role == 'cashier';

    return Consumer3<POSProvider, FinancialProvider, InventoryProvider>(
      builder: (context, provider, fin, inv, _) {
        final totalSales = provider.sales.fold(0.0, (sum, sale) => sum + sale.total);
        final saleCount = provider.sales.length;
        final netProfit = (fin.overview?['net_profit'] as num?)?.toDouble() ?? provider.monthlyProfit;
        final lowStock = inv.lowStockCount;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final spacing = 12.0;
              final count = isCashier ? 2 : (constraints.maxWidth >= 680 ? 4 : 2);
              final cardWidth = (constraints.maxWidth - (spacing * (count - 1))) / count;
              final cards = <Widget>[
                _buildSummaryCard(
                  isCashier ? 'Mauzo Yangu' : 'Jumla ya Mauzo',
                  CurrencyFormatter.format(totalSales),
                  Icons.payments_rounded,
                  AppTheme.primaryColor,
                  subtitle: 'Mauzo',
                ),
                _buildSummaryCard(
                  isCashier ? 'Idadi ya Mauzo Yangu' : 'Idadi ya Mauzo',
                  saleCount.toString(),
                  Icons.receipt_long_rounded,
                  AppTheme.secondaryColor,
                  subtitle: 'Risiti',
                ),
                if (!isCashier)
                  _buildSummaryCard(
                    'Net Profit',
                    CurrencyFormatter.format(netProfit),
                    Icons.trending_up_rounded,
                    netProfit >= 0 ? Colors.green : AppTheme.errorColor,
                    subtitle: 'Faida',
                  ),
                if (!isCashier)
                  _buildSummaryCard(
                    'Low Stock',
                    lowStock.toString(),
                    Icons.warning_amber_rounded,
                    Colors.orange,
                    subtitle: 'Bidhaa chache',
                  ),
              ];

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: cards.map((card) => SizedBox(width: cardWidth, child: card)).toList(),
              );
            },
          ),
        ).animate().fadeIn().slideX(begin: 0.1);
      },
    );
  }

  Widget _buildReportCenterLinks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: _quickLink('Sales', Icons.bar_chart_rounded, () {}),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _quickLink('Financial', Icons.account_balance_wallet_rounded, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const FinancialScreen()));
              }),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _quickLink('Inventory', Icons.inventory_2_rounded, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const StockScreen()));
              }),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 120.ms);
  }

  Widget _quickLink(String label, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white.withOpacity(0.16),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, IconData icon, Color color, {String? subtitle}) {
    return KpiCard(
      title: label,
      value: value,
      icon: icon,
      accentColor: color,
      subtitle: subtitle,
      height: 120,
      padding: const EdgeInsets.all(12),
    );
  }

  Widget _buildFilters() {
    final filters = ['Zote', 'Leo', 'Wiki Hii', 'Mwezi Huu'];
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;

          return FilterChip(
            selected: isSelected,
            label: Text(filter),
            onSelected: (selected) {
              setState(() {
                _selectedFilter = filter;
              });
            },
            backgroundColor: AppTheme.surfaceColor,
            selectedColor: AppTheme.primaryColor.withOpacity(0.2),
            checkmarkColor: AppTheme.primaryColor,
            labelStyle: TextStyle(
              color: isSelected ? AppTheme.primaryColor : AppTheme.onSurfaceSubtle,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 4,
        onTap: (index) {
          if (index != 4) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => MainWrapper(initialPage: index)),
            );
          }
        },
      ),
      appBar: AppBar(
        title: const Text('Reports Center', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _buildSummaryCards(),
                      _buildReportCenterLinks(),
                      const SizedBox(height: 14),
                      _buildFilters(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Container(
                          decoration: AppTheme.cardDecoration,
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => setState(() {}),
                            style: const TextStyle(color: AppTheme.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Tafuta ankara au mteja...',
                              prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryColor),
                              suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, color: AppTheme.onSurfaceSubtle),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                            ),
                          ),
                        ),
                      ).animate().fadeIn().slideY(begin: -0.2),
                    ],
                  ),
                ),
                Consumer<POSProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.sales.isEmpty) {
                      return const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
                      );
                    }

                    final now = DateTime.now();
                    final sales = provider.sales.where((sale) {
                      // Search filter
                      final query = _searchController.text.toLowerCase();
                      final matchesSearch = sale.transactionNumber.toLowerCase().contains(query) ||
                          (sale.customerName?.toLowerCase().contains(query) ?? false);

                      if (!matchesSearch) return false;

                      // Date filter
                      if (_selectedFilter == 'Zote') return true;
                      
                      final saleDate = sale.createdAt;
                      if (_selectedFilter == 'Leo') {
                        return saleDate.year == now.year && saleDate.month == now.month && saleDate.day == now.day;
                      } else if (_selectedFilter == 'Wiki Hii') {
                        final weekAgo = now.subtract(const Duration(days: 7));
                        return saleDate.isAfter(weekAgo);
                      } else if (_selectedFilter == 'Mwezi Huu') {
                        return saleDate.year == now.year && saleDate.month == now.month;
                      }
                      return true;
                    }).toList();

                    if (sales.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.history_rounded, size: 64, color: AppTheme.onSurfaceSubtle.withOpacity(0.3)),
                              ),
                              const SizedBox(height: 24),
                              Text('Hakuna mauzo bado', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
                            ],
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final txn = sales[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildTransactionCard(txn, index),
                            );
                          },
                          childCount: sales.length,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(model.Transaction txn, int index) {
    final formattedDate = DateFormat('dd MMM yyyy • HH:mm').format(txn.createdAt);
    bool isCredit = txn.paymentMethod == 'credit';

    return Container(
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _showInvoicePreview(txn),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.receipt_long_rounded, color: AppTheme.primaryColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        txn.transactionNumber,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$formattedDate\n${txn.customerName ?? "Walk-in"}',
                        style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: (isCredit ? AppTheme.errorColor : AppTheme.secondaryColor).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          txn.paymentMethod.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isCredit ? AppTheme.errorColor : AppTheme.secondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(txn.total),
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceSubtle),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, curve: Curves.easeOutQuad);
  }

  void _showInvoicePreview(model.Transaction txn) {
    // Prevent stacking multiple bottom-sheets when user taps fast.
    if (_isPreviewOpen) return;
    _isPreviewOpen = true;

    final company = context.read<AuthProvider>().company;
    final List<String> documentTypes = ['INVOICE', 'DELIVERY NOTE', 'QUOTATION', 'ORDER', 'PAYMENT SLIP'];
    String selectedType = documentTypes.first;

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              const Text('Chagua Aina ya Hati', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: documentTypes.map((type) {
                    final isSelected = selectedType == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(type, style: TextStyle(
                          fontSize: 12, 
                          color: isSelected ? AppTheme.primaryColor : AppTheme.onSurfaceSubtle,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                        )),
                        onSelected: (_) {
                          setModalState(() {
                            selectedType = type;
                          });
                        },
                        backgroundColor: AppTheme.surfaceColor,
                        selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                        checkmarkColor: AppTheme.primaryColor,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: DocumentPreview(
                    title: selectedType,
                    documentNumber: txn.transactionNumber,
                    date: txn.createdAt.toString().split(' ')[0],
                    company: {
                      'name': company?.name ?? 'DUKA-SALES',
                      'address': company?.address ?? 'Tanzania',
                      'logo': company?.logo,
                    },
                    client: {'name': txn.customerName ?? 'Mteja wa Kawaida', 'phone': ''},
                    items: txn.items.map((i) => i.toJson()).toList(),
                    subtotal: txn.subtotal,
                    tax: txn.taxAmount,
                    discount: txn.discountAmount,
                    total: txn.total,
                    type: selectedType,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                        label: const Text('FUNGA'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            PdfExportService.exportDocument(
                              title: selectedType,
                              documentNumber: txn.transactionNumber,
                              date: txn.createdAt.toString().split(' ')[0],
                              company: {
                                'name': company?.name ?? 'DUKA-SALES',
                                'address': company?.address ?? 'Tanzania',
                                'logo': company?.logo,
                              },
                              client: {'name': txn.customerName ?? 'Mteja wa Kawaida', 'phone': ''},
                              items: txn.items.map((i) => i.toJson()).toList(),
                              subtotal: txn.subtotal,
                              tax: txn.taxAmount,
                              discount: txn.discountAmount,
                              total: txn.total,
                              type: selectedType,
                            );
                          },
                          icon: const Icon(Icons.picture_as_pdf_rounded),
                          label: const Text('PAKUA PDF'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      if (mounted) {
        setState(() => _isPreviewOpen = false);
      } else {
        _isPreviewOpen = false;
      }
    });
  }
}
