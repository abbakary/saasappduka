import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animations/animations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_bottom_nav.dart';
import 'home_screen.dart';
import '../auth/login_screen.dart';
import '../inventory/inventory_screen.dart';
import '../pos/pos_screen.dart';
import '../reports/sales_history_screen.dart';
import '../debts/debt_screen.dart';
import '../../utils/app_localizations.dart';

class MainWrapper extends StatefulWidget {
  final int initialPage;
  const MainWrapper({super.key, this.initialPage = 2});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class MainWrapperScope extends InheritedWidget {
  final int page;
  final void Function(int) setPage;

  const MainWrapperScope({
    super.key,
    required this.page,
    required this.setPage,
    required super.child,
  });

  static MainWrapperScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainWrapperScope>();
  }

  @override
  bool updateShouldNotify(MainWrapperScope oldWidget) {
    return page != oldWidget.page;
  }
}

class _MainWrapperState extends State<MainWrapper> {
  late int _page; // Nyumbani (Home) as default

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
  }

  final List<Widget> _screens = [
    const PosScreen(isInsideWrapper: true), // POS
    const InventoryScreen(isInsideWrapper: true), // Products
    const HomeScreen(isInsideWrapper: true), // Home
    const DebtScreen(isInsideWrapper: true), // Madeni (Debts/Payments)
    const SalesHistoryScreen(isInsideWrapper: true), // Reports/History
  ];

  bool _isAllowed(int index, String? role) {
    final userRole = role ?? 'cashier';
    if (userRole == 'super_admin' || userRole == 'admin' || userRole == 'manager') return true;
    
    // Cashier allowed pages
    // 0: POS, 1: Inventory (Read-only), 2: Home, 3: Debts/Credits, 4: Sales History
    return true; // Cashier is now allowed to access all main sections, but some will be read-only
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (!authProvider.isAuthenticated) {
      return const LoginScreen();
    }

    final role = authProvider.user?.role;
    
    // Safety check: if current page is not allowed for role, reset to Home
    if (!_isAllowed(_page, role)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _page = 2);
      });
    }

    return Scaffold(
      extendBody: true,
      body: MainWrapperScope(
        page: _page,
        setPage: (index) => setState(() => _page = index),
        child: PageTransitionSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, primaryAnimation, secondaryAnimation) {
            return FadeThroughTransition(
              animation: primaryAnimation,
              secondaryAnimation: secondaryAnimation,
              fillColor: AppTheme.backgroundColor,
              child: child,
            );
          },
          child: _isAllowed(_page, role)
              ? _screens[_page]
              : Center(child: Text(context.tr.t('accessDenied'))),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _page,
        role: role,
        onTap: (index) => setState(() => _page = index),
      ),
    );
  }
}
