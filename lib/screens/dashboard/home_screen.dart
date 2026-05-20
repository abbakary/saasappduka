import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animations/animations.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dio/dio.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_localizations.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_bottom_nav.dart';
import 'main_wrapper.dart';
import '../inventory/inventory_screen.dart';
import '../inventory/stock_screen.dart';
import '../customers/customer_screen.dart';
import '../pos/pos_screen.dart';
import '../pos/returns_screen.dart';
import '../reports/sales_history_screen.dart';
import '../debts/debt_screen.dart';
import '../purchase/purchase_screen.dart';
import '../financial/financial_screen.dart';
import '../../widgets/ad_banner.dart';
import '../../providers/ad_provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/financial_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/event_provider.dart';
import '../../services/report_service.dart';
import '../reports/report_preview_screen.dart';
import '../../widgets/events_marquee.dart';
import '../events/events_screen.dart';
import '../../widgets/kpi_card.dart';

class HomeScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const HomeScreen({super.key, this.isInsideWrapper = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Future<List<String>>? _insightsFuture;
  final List<Color> _insightColors = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.indigo,
    Colors.teal,
    Colors.pink,
  ];
  late final AnimationController _colorAnimationController;
  
  // Insights dynamic display
  final PageController _insightPageController = PageController();
  Timer? _insightTimer;
  int _activeInsightIndex = 0;
  final List<List<Color>> _insightPalettes = [
    [const Color(0xFFD4145A), const Color(0xFFFBB03B)], // Fuchsia to Orange
    [const Color(0xFF009245), const Color(0xFFFCEE21)], // Green to Yellow
    [const Color(0xFF662D8C), const Color(0xFFED1E79)], // Purple to Pink
    [const Color(0xFF2E3192), const Color(0xFF1BFFFF)], // Blue to Cyan
    [const Color(0xFF614385), const Color(0xFF516395)], // Indigo/Violet
    [const Color(0xFF02AABD), const Color(0xFF00CDAC)], // Teal
    [const Color(0xFFFF512F), const Color(0xFFDD2476)], // Red to Pink
    [const Color(0xFF1a2a6c), const Color(0xFFb21f1f)], // Midnight
  ];

  AppLocalizations get tr => context.tr;

  @override
  void initState() {
    super.initState();
    _colorAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _colorAnimationController.repeat();
    
    _startInsightTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInsights();
      _fetchData();
    });
  }

  void _fetchInsights() {
     final lang = context.read<LanguageProvider>().locale.languageCode;
     setState(() {
       _insightsFuture = ReportService().getInsights(language: lang);
     });
   }

  void _startInsightTimer() {
    _insightTimer?.cancel();
    _insightTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_insightPageController.hasClients) {
        _activeInsightIndex++;
        _insightPageController.nextPage(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _colorAnimationController.dispose();
    _insightPageController.dispose();
    _insightTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchData() async {
    final user = context.read<AuthProvider>().user;
    final cashierId = user?.role == 'cashier' ? user?.id : null;
    final lang = context.read<LanguageProvider>().locale.languageCode;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<POSProvider>().fetchSales(cashierId: cashierId);
      context.read<FinancialProvider>().fetchExpenditures();
      context.read<FinancialProvider>().fetchSalaries();
      // Fetch overview for 'today' to match the daily KPI cards
      context.read<FinancialProvider>().fetchOverview(period: 'today');
      context.read<InventoryProvider>().fetchProducts();
      context.read<CustomerProvider>().fetchCustomers();
      context.read<AdProvider>().fetchAds();
      context.read<EventProvider>().fetchEvents(language: lang);
    });
  }

  void _showCloseShiftDialog() {
    final TextEditingController cashController = TextEditingController();
    bool isSubmitting = false;
    bool isLoadingSummary = false;
    String? dialogError;

    String extractErrorMessage(Object error) {
      if (error is DioException) {
        if (error.type == DioExceptionType.connectionError || 
            error.type == DioExceptionType.connectionTimeout) {
          return 'Imeshindwa kuunganisha na seva. Tafadhali hakikisha seva inafanya kazi.';
        }
        final data = error.response?.data;
        if (data is Map<String, dynamic>) {
          final detail = data['detail']?.toString();
          if (detail != null && detail.isNotEmpty) return detail;
          final message = data['message']?.toString();
          if (message != null && message.isNotEmpty) return message;
        }
        if (error.message != null && error.message!.isNotEmpty) return error.message!;
      }
      final raw = error.toString();
      if (raw.contains('Invalid token')) return 'Kikao kimeisha. Tafadhali ingia tena.';
      return 'Imeshindwa kutuma ombi. Jaribu tena.';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            tr.t('closeShift'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr.t('enterCashInDrawer'),
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cashController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) {
                  if (dialogError != null) {
                    setState(() => dialogError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: tr.t('cashAmount'),
                  prefixIcon: const Icon(
                    Icons.account_balance_wallet,
                    color: AppTheme.primaryColor,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.errorColor.withOpacity(0.35)),
                  ),
                  child: Text(
                    dialogError!,
                    style: const TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: isLoadingSummary
                    ? null
                    : () async {
                        setState(() => isLoadingSummary = true);
                        try {
                          final summary = await ReportService()
                              .getShiftSummary();
                          if (!mounted) return;
                          final user = context.read<AuthProvider>().user;
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ReportPreviewScreen(
                                    reportData: summary,
                                    role: user?.role,
                                  ),
                            ),
                          );
                        } catch (e) {
                          setState(() => dialogError = extractErrorMessage(e));
                        } finally {
                          setState(() => isLoadingSummary = false);
                        }
                      },
                icon: isLoadingSummary
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.visibility_outlined),
                label: Text(tr.t('previewReportFirst')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.secondaryColor,
                  side: const BorderSide(color: AppTheme.secondaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(context),
              child: Text(tr.t('cancel')),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final cash = double.tryParse(cashController.text);
                      if (cash == null) {
                        setState(() => dialogError = tr.t('invalidAmount'));
                        return;
                      }

                      setState(() => isSubmitting = true);
                      try {
                        final result = await ReportService().closeShift(
                          cash,
                          'Flutter POS',
                        );
                        if (!mounted) return;
                        Navigator.pop(context);

                        // Show Result Dialog
                        showDialog(
                          context: this.context,
                          useRootNavigator: true,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            title: Text(
                              tr.t('done'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  tr.t('shiftClosedMsg'),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(tr.t('expectedCash')),
                                          Text(
                                            CurrencyFormatter.format(
                                              result['expected_cash'] ?? 0.0,
                                            ),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(tr.t('difference')),
                                          Text(
                                            CurrencyFormatter.format(
                                              result['discrepancy'] ?? 0.0,
                                            ),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  (result['discrepancy'] ??
                                                          0.0) <
                                                      0
                                                  ? Colors.red
                                                  : Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(tr.t('actualCash')),
                                          Text(
                                            CurrencyFormatter.format(cash),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(tr.t('ok')),
                              ),
                            ],
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        setState(() => isSubmitting = false);
                        setState(() => dialogError = extractErrorMessage(e));
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(tr.t('closeShiftButton')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final company = authProvider.company;

    return Scaffold(
      bottomNavigationBar: widget.isInsideWrapper
          ? null
          : CustomBottomNavBar(
              currentIndex: 2,
              role: user?.role,
              onTap: (index) {
                if (index != 2) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const MainWrapper(),
                    ),
                  );
                }
              },
            ),
      body: RefreshIndicator(
        onRefresh: _fetchData,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 220,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.primaryColor,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppTheme.primaryColor, AppTheme.accentColor],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                _buildCompanyLogo(company),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'DUKA-SALES',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      Text(
                                        company?.name.toUpperCase() ?? 'SMART POS',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.7),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () => _showCloseShiftDialog(),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.lock_clock_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => authProvider.logout(),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.power_settings_new_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Consumer<LanguageProvider>(
                                builder: (context, lang, _) => GestureDetector(
                                  onTap: () {
                                    final newCode = lang.isSwahili ? 'en' : 'sw';
                                    lang.setLanguage(newCode);
                                    _fetchInsights();
                                    _fetchData();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      lang.isSwahili ? 'EN' : 'SW',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        tr.t('dashboard'),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ).animate().fadeIn().slideX(begin: -0.2),
                      Text(
                        user?.email ?? "email@gmail.com",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildStatsCard(context, company),
                    const SizedBox(height: 20),
                    _buildUshauriCard(),
                    const SizedBox(height: 24),
                    Consumer<EventProvider>(
                      builder: (context, ev, _) {
                        final role = context.read<AuthProvider>().user?.role ?? 'cashier';
                        final isAdmin = role == 'admin' || role == 'super_admin';
                        return EventsMarquee(
                          events: ev.events,
                          isAdmin: isAdmin,
                          onOpen: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const EventsScreen()),
                            );
                          },
                          onAdd: isAdmin
                              ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const EventsScreen(openCreate: true)),
                                  );
                                }
                              : null,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    if (user?.role != 'cashier') ...[
                      _buildFinanceImpactSection(context),
                      const SizedBox(height: 20),
                    ],
                    _buildKPISection(context, user?.role),
                    const SizedBox(height: 24),
                    const AdBanner(placement: 'dashboard'),
                    const SizedBox(height: 24),
                    Text(
                      tr.t('features'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 16),
                    _buildFeaturesGrid(context, user?.role),
                    const SizedBox(height: 120), // Space for bottom bar
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceImpactSection(BuildContext context) {
    return Consumer<FinancialProvider>(
      builder: (context, fin, _) {
        final overview = fin.overview;
        
        // Use backend data if available, fallback to local calculations if backend is zero/missing
        double netProfit = (overview?['net_profit'] ?? overview?['total_profit'] as num?)?.toDouble() ?? 0;
        double cashflow = (overview?['cashflow'] ?? overview?['total_paid'] as num?)?.toDouble() ?? 0;
        double salary = (overview?['salary_total'] ?? overview?['my_salary_total'] as num?)?.toDouble() ?? 0;
        double expenditures = (overview?['expenditure_total'] as num?)?.toDouble() ?? 0;
        
        // LOCAL FALLBACKS (If backend returns 0 but local list has data)
        if (expenditures == 0 && fin.todayExpenditure > 0) {
          expenditures = fin.todayExpenditure;
        }
        if (salary == 0 && fin.getTotalSalaries() > 0) {
          // This is a bit tricky since getTotalSalaries is for the month, 
          // but for now we prioritize showing something real over zero.
          // In 'today' mode, we'd ideally have todaySalaries.
        }

        final trend = (overview?['trend'] as List?) ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr.t('financialPerformance'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildKPICard(context, tr.t('netProfit'), CurrencyFormatter.formatShort(netProfit), Icons.trending_up_rounded, netProfit >= 0 ? Colors.green : AppTheme.errorColor, width: 220),
                  const SizedBox(width: 12),
                  _buildKPICard(context, tr.t('cashflow'), CurrencyFormatter.formatShort(cashflow), Icons.account_balance_rounded, cashflow >= 0 ? AppTheme.secondaryColor : AppTheme.errorColor, width: 220),
                  const SizedBox(width: 12),
                  _buildKPICard(context, tr.t('salaries'), CurrencyFormatter.formatShort(salary), Icons.people_alt_rounded, Colors.amber.shade700, width: 220),
                  const SizedBox(width: 12),
                  _buildKPICard(context, tr.t('expenditures'), CurrencyFormatter.formatShort(expenditures), Icons.money_off_rounded, AppTheme.errorColor, width: 220),
                ],
              ),
            ),
            if (trend.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                decoration: AppTheme.cardDecoration,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr.t('revenueVsExpense'),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 160,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            barGroups: trend.asMap().entries.map((entry) {
                              final index = entry.key;
                              final row = entry.value;
                              final revenue = ((row['revenue'] as num?)?.toDouble() ?? 0).abs();
                              final expense = ((row['expenses'] as num?)?.toDouble() ?? 0).abs();
                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: revenue, 
                                    color: Colors.green, 
                                    width: 14, 
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4))
                                  ),
                                  BarChartRodData(
                                    toY: expense, 
                                    color: Colors.redAccent, 
                                    width: 14, 
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4))
                                  ),
                                ],
                              );
                            }).toList(),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() >= 0 && value.toInt() < trend.length) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8.0),
                                        child: Text(trend[value.toInt()]['month']?.toString() ?? '', style: const TextStyle(fontSize: 10, color: AppTheme.onSurfaceSubtle, fontWeight: FontWeight.bold)),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(show: false),
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipColor: (group) => AppTheme.surfaceColor,
                                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                  return BarTooltipItem(
                                    CurrencyFormatter.formatShort(rod.toY),
                                    TextStyle(color: rod.color, fontWeight: FontWeight.bold, fontSize: 12),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.08);
      },
    );
  }

  Widget _buildUshauriCard() {
    return FutureBuilder<List<String>>(
      future: _insightsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty)
          return const SizedBox.shrink();

        final insights = snapshot.data!;

        return Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.secondaryColor.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              PageView.builder(
                controller: _insightPageController,
                onPageChanged: (index) {
                  setState(() {
                    _activeInsightIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final actualIndex = index % insights.length;
                  final insight = insights[actualIndex];
                  final palette = _insightPalettes[actualIndex % _insightPalettes.length];

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: palette,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withOpacity(0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 14),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${tr.t('insights').toUpperCase()} ${actualIndex + 1}/${insights.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              tr.t('liveUpdates').toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          insight,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                      ],
                    ),
                  );
                },
              ),
              // Dots Indicator
              Positioned(
                bottom: 16,
                left: 20,
                child: Row(
                  children: List.generate(insights.length, (index) {
                    final isSelected = (_activeInsightIndex % insights.length) == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 6),
                      height: 6,
                      width: isSelected ? 24 : 6,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
              // Navigation buttons
              Positioned(
                bottom: 10,
                right: 10,
                child: Row(
                  children: [
                    _buildNavButton(
                      icon: Icons.chevron_left_rounded,
                      onTap: () {
                        _insightPageController.previousPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                        _startInsightTimer(); // Reset timer on manual nav
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildNavButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: () {
                        _insightPageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                        _startInsightTimer(); // Reset timer on manual nav
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1);
      },
    );
  }

  Widget _buildNavButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context, dynamic company) {
    return Consumer<POSProvider>(
      builder: (context, posProvider, child) {
        return Container(
          width: double.infinity,
          decoration: AppTheme.cardDecoration,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.store_rounded,
                        color: AppTheme.secondaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        company?.name.toUpperCase() ?? "DUKA-SALES",
                        style: const TextStyle(
                          color: AppTheme.secondaryColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        context.read<AuthProvider>().user?.role.toUpperCase() ?? 'USER',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  tr.t('myTodaySales'),
                  style: const TextStyle(
                    color: AppTheme.onSurfaceSubtle,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          CurrencyFormatter.format(posProvider.todaySales),
                          style: const TextStyle(
                            color: AppTheme.onSurface,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final companyPhone = company?.phone;
                            if (companyPhone == null || companyPhone.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tr.t('pleaseSetCompanyPhoneFirst'),
                                  ),
                                ),
                              );
                              return;
                            }
                            try {
                              await ReportService().sendDailyReport(
                                companyPhone,
                              );
                              if (mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      tr.t('reportSentSuccessfully'),
                                    ),
                                    backgroundColor: AppTheme.primaryColor,
                                  ),
                                );
                            } catch (e) {
                              if (mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(tr.t('failedToSendReport')),
                                    backgroundColor: AppTheme.errorColor,
                                  ),
                                );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.sms_outlined,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            final user = context.read<AuthProvider>().user;
                            final cashierId = user?.role == 'cashier' ? user?.id : null;
                            posProvider.fetchSales(cashierId: cashierId);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: posProvider.isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.refresh_rounded,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1);
      },
    );
  }

  Widget _buildKPISection(BuildContext context, String? role) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCashier = role == 'cashier';
    final isTablet = screenWidth >= 720;
    final columns = isTablet ? 3 : 2;
    final spacing = 12.0;
    final cardWidth = ((screenWidth - 40) - ((columns - 1) * spacing)) / columns;

    final cards = <Widget>[
      if (role == 'admin' || role == 'manager')
        Consumer<POSProvider>(
          builder: (context, pos, _) => _buildKPICard(
            context,
            tr.t('grossProfitToday'),
            CurrencyFormatter.formatShort(pos.todayProfit),
            Icons.auto_graph_rounded,
            Colors.teal,
            subtitle: tr.t('today'),
            width: cardWidth,
          ),
        ),
      if (role == 'admin' || role == 'manager')
        Consumer<POSProvider>(
          builder: (context, pos, _) => _buildKPICard(
            context,
            tr.t('grossProfitMonth'),
            CurrencyFormatter.formatShort(pos.monthlyProfit),
            Icons.account_balance_wallet_rounded,
            Colors.indigo,
            subtitle: tr.t('thisMonth'),
            width: cardWidth,
          ),
        ),
      if (role != 'cashier')
        Consumer<POSProvider>(
          builder: (context, pos, _) => _buildKPICard(
            context,
            tr.t('salesThisMonth'),
            CurrencyFormatter.formatShort(pos.monthlySales),
            Icons.trending_up_rounded,
            AppTheme.primaryColor,
            subtitle: tr.t('thisMonth'),
            width: cardWidth,
          ),
        ),
      if (role == 'admin' || role == 'manager')
        Consumer<FinancialProvider>(
          builder: (context, fin, _) => _buildKPICard(
            context,
            tr.t('expendituresToday'),
            CurrencyFormatter.formatShort(fin.todayExpenditure),
            Icons.trending_down_rounded,
            AppTheme.errorColor,
            subtitle: tr.t('today'),
            width: cardWidth,
          ),
        ),
      if (role != 'cashier')
        Consumer<InventoryProvider>(
          builder: (context, inv, _) => _buildKPICard(
            context,
            tr.t('lowStockItems'),
            inv.lowStockCount.toString(),
            Icons.warning_amber_rounded,
            Colors.orange,
            subtitle: tr.t('lowStockSubtitle'),
            width: cardWidth,
          ),
        ),
      if (role == 'admin' || role == 'manager')
        Consumer<CustomerProvider>(
          builder: (context, cust, _) => _buildKPICard(
            context,
            tr.t('allCustomers'),
            cust.customers.length.toString(),
            Icons.people_rounded,
            AppTheme.secondaryColor,
            subtitle: tr.t('totalLabel'),
            width: cardWidth,
          ),
        ),
      // Cashier specific cards
      if (isCashier) ...[
        Consumer<POSProvider>(
          builder: (context, pos, _) => _buildKPICard(
            context,
            tr.t('mySalesToday'),
            CurrencyFormatter.formatShort(pos.todaySales),
            Icons.shopping_bag_rounded,
            AppTheme.primaryColor,
            subtitle: tr.t('today'),
            width: cardWidth,
          ),
        ),
        Consumer<POSProvider>(
          builder: (context, pos, _) => _buildKPICard(
            context,
            tr.t('receiptCount'),
            pos.todaySalesCount.toString(),
            Icons.receipt_long_rounded,
            AppTheme.secondaryColor,
            subtitle: tr.t('today'),
            width: cardWidth,
          ),
        ),
        _buildKPICard(
          context,
          tr.t('shiftStatus'),
          tr.t('ongoing'),
          Icons.timer_rounded,
          Colors.orange,
          subtitle: tr.t('cashierShift'),
          width: cardWidth,
        ),
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr.t('kpis'),
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 16),
        Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards,
        ),
      ],
    );
  }

  Widget _buildKPICard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color, {
    double? width,
    String? subtitle,
  }) {
    return SizedBox(
      width: width,
      child: KpiCard(
        title: title,
        value: value,
        icon: icon,
        accentColor: color,
        subtitle: subtitle,
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1);
  }

  Widget _buildFeaturesGrid(BuildContext context, String? role) {
    final allFeatures = [
      {
        'id': 'sell',
        'icon': Icons.shopping_cart_rounded,
        'label': tr.t('sell'),
        'color': AppTheme.primaryColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'returns',
        'icon': Icons.assignment_return_rounded,
        'label': tr.t('returns'),
        'color': AppTheme.errorColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'events',
        'icon': Icons.event_available_rounded,
        'label': tr.t('events'),
        'color': AppTheme.secondaryColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'products',
        'icon': Icons.inventory_2_rounded,
        'label': tr.t('products'),
        'color': AppTheme.secondaryColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'stock',
        'icon': Icons.store_rounded,
        'label': tr.t('stock'),
        'color': AppTheme.accentColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'customers',
        'icon': Icons.people_alt_rounded,
        'label': tr.t('customers'),
        'color': AppTheme.primaryColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'debts',
        'icon': Icons.account_balance_wallet_rounded,
        'label': tr.t('debts'),
        'color': AppTheme.errorColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'reports',
        'icon': Icons.bar_chart_rounded,
        'label': tr.t('reports'),
        'color': AppTheme.secondaryColor,
        'roles': ['admin', 'manager', 'cashier'],
      },
      {
        'id': 'purchases',
        'icon': Icons.shopping_bag_rounded,
        'label': tr.t('purchases'),
        'color': AppTheme.primaryColor,
        'roles': ['admin', 'manager'],
      },
      {
        'id': 'financials',
        'icon': Icons.payments_rounded,
        'label': tr.t('financials'),
        'color': AppTheme.accentColor,
        'roles': ['admin', 'manager'],
      },
    ];

    final features = allFeatures.where((f) {
      final roles = f['roles'] as List<String>;
      return roles.contains(role ?? 'cashier');
    }).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.8,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final f = features[index];
        return _buildFeatureItem(
          context,
          f['id'] as String,
          f['icon'] as IconData,
          f['label'] as String,
          f['color'] as Color,
          index,
        );
      },
    );
  }

  Widget _buildFeatureItem(
    BuildContext context,
    String id,
    IconData icon,
    String label,
    Color color,
    int index,
  ) {
    return Container(
          decoration: AppTheme.cardDecoration,
          child: InkWell(
            onTap: () {
              Widget? screen;
              
              if (id == 'sell') {
                screen = const PosScreen();
              } else if (id == 'returns') {
                screen = const ReturnsScreen();
              } else if (id == 'events') {
                screen = const EventsScreen();
              } else if (id == 'products') {
                screen = const InventoryScreen();
              } else if (id == 'stock') {
                screen = const StockScreen();
              } else if (id == 'customers') {
                screen = const CustomerScreen();
              } else if (id == 'debts') {
                screen = const DebtScreen();
              } else if (id == 'reports') {
                if (widget.isInsideWrapper) {
                  final scope = MainWrapperScope.maybeOf(context);
                  if (scope != null) {
                    scope.setPage(4);
                    return;
                  }
                }
                screen = const SalesHistoryScreen();
              } else if (id == 'purchases') {
                screen = const PurchaseScreen();
              } else if (id == 'financials') {
                screen = const FinancialScreen();
              }

              if (screen != null) {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        screen!,
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          return FadeThroughTransition(
                            animation: animation,
                            secondaryAnimation: secondaryAnimation,
                            child: child,
                          );
                        },
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: color),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(delay: (400 + (index * 50)).ms)
        .scale(delay: (400 + (index * 50)).ms);
  }

  Widget _buildCompanyLogo(dynamic company) {
    final logoUrl = AppConstants.getFullImageUrl(company?.logo);

    if (logoUrl.isEmpty) {
      return _buildCompanyLogoFallback();
    }

    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          logoUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) =>
              _buildCompanyLogoFallback(),
        ),
      ),
    );
  }

  Widget _buildCompanyLogoFallback() {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.store_rounded, color: Colors.white, size: 28),
    );
  }
}
