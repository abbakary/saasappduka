import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/financial_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../dashboard/main_wrapper.dart';

class FinancialScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const FinancialScreen({super.key, this.isInsideWrapper = false});

  @override
  State<FinancialScreen> createState() => _FinancialScreenState();
}

class _FinancialScreenState extends State<FinancialScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _period = 'this_month';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinancialProvider>().fetchSalaries();
      context.read<FinancialProvider>().fetchExpenditures();
      context.read<FinancialProvider>().fetchOverview(period: _period);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 2, // Map to Home or a separate index if needed, but usually accessible from Home
        onTap: (index) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainWrapper()),
          );
        },
      ),
      appBar: AppBar(
        title: const Text('Mishahara na Matumizi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Mishahara', icon: Icon(Icons.people_rounded)),
            Tab(text: 'Matumizi', icon: Icon(Icons.account_balance_wallet_rounded)),
          ],
        ),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildFinancialSummary(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      const Text('Period: ', style: TextStyle(fontWeight: FontWeight.w600)),
                      DropdownButton<String>(
                        value: _period,
                        items: const [
                          DropdownMenuItem(value: 'today', child: Text('Today')),
                          DropdownMenuItem(value: 'this_week', child: Text('This Week')),
                          DropdownMenuItem(value: 'this_month', child: Text('This Month')),
                          DropdownMenuItem(value: 'this_year', child: Text('This Year')),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _period = value);
                          context.read<FinancialProvider>().fetchOverview(period: value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _SalaryList(),
            _ExpenditureList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFinancialSummary() {
    return Consumer<FinancialProvider>(
      builder: (context, provider, _) {
        final totalSalaries = provider.getTotalSalaries();
        final totalExpenditures = provider.getTotalExpenditure();

        final overview = provider.overview;
        final netProfit = (overview?['net_profit'] as num?)?.toDouble() ?? 0;
        final cashflow = (overview?['cashflow'] as num?)?.toDouble() ?? 0;
        final trend = (overview?['trend'] as List?) ?? [];

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      'Jumla ya Mishahara',
                      CurrencyFormatter.format(totalSalaries),
                      Icons.people_outline_rounded,
                      AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSummaryItem(
                      'Jumla ya Matumizi',
                      CurrencyFormatter.format(totalExpenditures),
                      Icons.money_off_rounded,
                      AppTheme.errorColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      'Net Profit',
                      CurrencyFormatter.format(netProfit),
                      netProfit >= 0 ? Icons.trending_up : Icons.trending_down,
                      netProfit >= 0 ? AppTheme.secondaryColor : AppTheme.errorColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSummaryItem(
                      'Cashflow',
                      CurrencyFormatter.format(cashflow),
                      Icons.account_balance,
                      cashflow >= 0 ? AppTheme.secondaryColor : AppTheme.errorColor,
                    ),
                  ),
                ],
              ),
              if (trend.isNotEmpty) ...[
                const SizedBox(height: 14),
                _buildMiniTrend(trend.cast<Map>()),
              ],
            ],
          ),
        ).animate().fadeIn().slideY(begin: -0.1);
      },
    );
  }

  Widget _buildMiniTrend(List<Map> trend) {
    final maxValue = trend
        .map((e) => ((e['revenue'] as num?)?.toDouble() ?? 0).abs())
        .fold<double>(1, (a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Revenue Trend (6 months)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: trend.map((row) {
              final value = ((row['revenue'] as num?)?.toDouble() ?? 0).abs();
              final height = ((value / maxValue) * 50).clamp(8, 50).toDouble();
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: height,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(row['month']?.toString() ?? '', style: const TextStyle(fontSize: 10)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog() {
    if (_tabController.index == 0) {
      _showAddSalaryDialog();
    } else {
      _showAddExpenditureDialog();
    }
  }

  void _showAddSalaryDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final monthController = TextEditingController(text: DateFormat('yyyy-MM').format(DateTime.now()));
    final notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Rekodi Mshahara', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController, 
                decoration: InputDecoration(
                  labelText: 'Jina la Mfanyakazi',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController, 
                decoration: InputDecoration(
                  labelText: 'Kiasi',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.money),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: monthController, 
                decoration: InputDecoration(
                  labelText: 'Mwezi (YYYY-MM)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.calendar_month_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController, 
                decoration: InputDecoration(
                  labelText: 'Maelezo (Hiari)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.notes),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Ghairi', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              if (nameController.text.isEmpty || amountController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tafadhali jaza jina na kiasi')),
                );
                return;
              }
              final success = await context.read<FinancialProvider>().addSalary({
                'staff_id': 'manual_${DateTime.now().millisecondsSinceEpoch}',
                'staff_name': nameController.text,
                'amount': double.tryParse(amountController.text) ?? 0,
                'month': monthController.text,
                'payment_date': DateTime.now().toIso8601String(),
                'notes': notesController.text,
              });
              if (success) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mshahara umerekodiwa')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Imeshindwa kurekodi mshahara')),
                );
              }
            },
            child: const Text('Hifadhi', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddExpenditureDialog() {
    final categoryController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Rekodi Matumizi', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: categoryController, 
                decoration: InputDecoration(
                  labelText: 'Aina ya Matumizi',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.category_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController, 
                decoration: InputDecoration(
                  labelText: 'Kiasi',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.money),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController, 
                decoration: InputDecoration(
                  labelText: 'Maelezo',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.description_outlined),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Ghairi', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              if (categoryController.text.isEmpty || amountController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tafadhali jaza aina na kiasi')),
                );
                return;
              }
              final success = await context.read<FinancialProvider>().addExpenditure({
                'category': categoryController.text,
                'amount': double.tryParse(amountController.text) ?? 0,
                'description': descController.text,
                'date': DateTime.now().toIso8601String(),
              });
              if (success) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Matumizi yamerekodiwa')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Imeshindwa kurekodi matumizi')),
                );
              }
            },
            child: const Text('Hifadhi', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _SalaryList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<FinancialProvider>(
      builder: (context, provider, _) {
        if (provider.isSalariesLoading) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
        }

        if (provider.salaryError != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, color: AppTheme.errorColor, size: 48),
                const SizedBox(height: 16),
                Text(provider.salaryError!, style: const TextStyle(color: AppTheme.onSurfaceSubtle)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => provider.fetchSalaries(),
                  child: const Text('Jaribu Tena'),
                ),
              ],
            ),
          );
        }

        if (provider.salaries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline_rounded, color: AppTheme.primaryColor.withOpacity(0.5), size: 64),
                const SizedBox(height: 16),
                const Text('Hakuna mishahara iliyorekodiwa', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: provider.salaries.length,
          itemBuilder: (context, index) {
            final salary = provider.salaries[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: AppTheme.cardDecoration,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  salary.staffName,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                ),
                subtitle: Text(
                  'Mwezi: ${salary.month}',
                  style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12),
                ),
                trailing: Text(
                  CurrencyFormatter.format(salary.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                    fontSize: 16,
                  ),
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, color: AppTheme.primaryColor, size: 24),
                ),
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.1);
          },
        );
      },
    );
  }
}

class _ExpenditureList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<FinancialProvider>(
      builder: (context, provider, _) {
        if (provider.isExpendituresLoading) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
        }

        if (provider.expenditureError != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, color: AppTheme.errorColor, size: 48),
                const SizedBox(height: 16),
                Text(provider.expenditureError!, style: const TextStyle(color: AppTheme.onSurfaceSubtle)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => provider.fetchExpenditures(),
                  child: const Text('Jaribu Tena'),
                ),
              ],
            ),
          );
        }

        if (provider.expenditures.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance_wallet_outlined, color: AppTheme.errorColor.withOpacity(0.5), size: 64),
                const SizedBox(height: 16),
                const Text('Hakuna matumizi yaliyorekodiwa', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: provider.expenditures.length,
          itemBuilder: (context, index) {
            final exp = provider.expenditures[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: AppTheme.cardDecoration,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  exp.category,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                ),
                subtitle: Text(
                  exp.description ?? '',
                  style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12),
                ),
                trailing: Text(
                  CurrencyFormatter.format(exp.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.errorColor,
                    fontSize: 16,
                  ),
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.money_off, color: AppTheme.errorColor, size: 24),
                ),
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.1);
          },
        );
      },
    );
  }
}
