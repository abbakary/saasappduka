import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/debt_service.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../dashboard/main_wrapper.dart';

class DebtScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const DebtScreen({super.key, this.isInsideWrapper = false});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> with SingleTickerProviderStateMixin {
  final DebtService _debtService = DebtService();
  List<dynamic> _debts = [];
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchDebts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchDebts() async {
    setState(() => _isLoading = true);
    try {
      final debts = await _debtService.getDebts();
      setState(() {
        _debts = debts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  double get _totalReceivables => _debts
      .where((d) => d['type'] == 'receivable')
      .fold(0.0, (sum, item) => sum + (item['remaining_amount'] ?? 0).toDouble());

  double get _totalPayables => _debts
      .where((d) => d['type'] == 'payable')
      .fold(0.0, (sum, item) => sum + (item['remaining_amount'] ?? 0).toDouble());

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isCashier = user?.role == 'cashier';

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 3,
        onTap: (index) {
          if (index != 3) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const MainWrapper()),
            );
          }
        },
      ),
      appBar: AppBar(
        title: const Text('Mikopo & Madeni', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        bottom: isCashier ? null : TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Nadai (Receivables)'),
            Tab(text: 'Nadaiwa (Payables)'),
          ],
        ),
      ),
      body: _isLoading
        ? Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
        : Column(
            children: [
              _buildSummarySection(isCashier),
              Expanded(
                child: isCashier 
                  ? _buildDebtList('receivable')
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildDebtList('receivable'),
                        _buildDebtList('payable'),
                      ],
                    ),
              ),
            ],
          ),
    );
  }

  Widget _buildSummarySection(bool isCashier) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryItem(
              'Jumla ya Madai',
              _totalReceivables,
              Icons.arrow_downward_rounded,
              Colors.greenAccent,
            ),
          ),
          if (!isCashier) ...[
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryItem(
                'Jumla ya Deni',
                _totalPayables,
                Icons.arrow_upward_rounded,
                Colors.orangeAccent,
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _buildSummaryItem(String label, double amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(amount),
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtList(String type) {
    final filteredDebts = _debts.where((d) => d['type'] == type).toList();

    if (filteredDebts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                type == 'receivable' ? Icons.money_off_rounded : Icons.check_circle_outline_rounded,
                size: 64,
                color: AppTheme.onSurfaceSubtle.withOpacity(0.3),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              type == 'receivable' ? 'Hakuna madai kwa sasa' : 'Hauna deni kwa sasa',
              style: const TextStyle(color: AppTheme.onSurfaceSubtle),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchDebts,
      backgroundColor: AppTheme.surfaceColor,
      color: AppTheme.primaryColor,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        itemCount: filteredDebts.length,
        physics: const BouncingScrollPhysics(),
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final debt = filteredDebts[index];
          return _buildDebtCard(debt, index, type);
        },
      ),
    );
  }

  Widget _buildDebtCard(dynamic debt, int index, String type) {
    final isReceivable = type == 'receivable';
    final accentColor = isReceivable ? AppTheme.secondaryColor : AppTheme.errorColor;
    
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showPaymentDialog(debt),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    isReceivable ? Icons.person_rounded : Icons.local_shipping_rounded,
                    color: accentColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        debt['entity_name'],
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 16),
                      ),
                      Text(
                        'Ref: ${debt['reference_number']}',
                        style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(debt['remaining_amount']),
                      style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.onSurfaceSubtle.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        debt['status'].toString().toUpperCase(),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.onSurfaceSubtle),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceSubtle, size: 20),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, curve: Curves.easeOutQuad);
  }

  void _showPaymentDialog(dynamic debt) {
    final amountController = TextEditingController(text: debt['remaining_amount'].toString());
    final isReceivable = debt['type'] == 'receivable';
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 24),
              Text(
                isReceivable ? 'Pokea Malipo' : 'Lipa Deni',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: AppTheme.onSurface),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Icon(
                      isReceivable ? Icons.person_rounded : Icons.local_shipping_rounded,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${isReceivable ? 'Mteja' : 'Muuzaji'}: ${debt['entity_name']}',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildField(
                isReceivable ? 'Kiasi cha Kupokea (Tsh)' : 'Kiasi cha Kulipa (Tsh)',
                amountController,
                Icons.payments_outlined,
              ),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: isReceivable ? AppTheme.primaryGradient : AppTheme.errorGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: (isReceivable ? AppTheme.primaryColor : AppTheme.errorColor).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await _debtService.recordPayment(
                        debt['id'], 
                        double.parse(amountController.text), 
                        'cash'
                      );
                      if (mounted) {
                        Navigator.pop(context);
                        _fetchDebts();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isReceivable ? 'Malipo yamepokelewa!' : 'Malipo yamefanyika!'),
                            backgroundColor: AppTheme.secondaryColor,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } catch (e) {
                      // handle error
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: Text(
                    isReceivable ? 'POKEA MALIPO' : 'LIPA DENI', 
                    style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
        const SizedBox(height: 10),
        Container(
          decoration: AppTheme.cardDecoration,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppTheme.onSurface, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 22),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              hintText: 'Weka ${label.toLowerCase()}',
              hintStyle: TextStyle(color: AppTheme.onSurfaceSubtle.withOpacity(0.4), fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
