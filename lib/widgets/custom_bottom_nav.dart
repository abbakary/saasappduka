import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final String? role;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.role,
  });

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final List<Map<String, dynamic>> allItems = [
      {'index': 0, 'icon': Icons.shopping_cart_rounded, 'label': tr.t('sell'), 'roles': ['admin', 'manager', 'cashier']},
      {'index': 1, 'icon': Icons.inventory_2_rounded, 'label': tr.t('products'), 'roles': ['admin', 'manager', 'cashier']},
      {'index': 2, 'icon': Icons.home_rounded, 'label': tr.t('home'), 'roles': ['admin', 'manager', 'cashier']},
      {'index': 3, 'icon': Icons.people_rounded, 'label': tr.t('debts'), 'roles': ['admin', 'manager', 'cashier']},
      {'index': 4, 'icon': Icons.bar_chart_rounded, 'label': tr.t('reports'), 'roles': ['admin', 'manager', 'cashier']},
    ];

    final items = allItems.where((item) {
      if (role == 'super_admin') return true;
      final roles = item['roles'] as List<String>;
      return roles.contains(role ?? 'cashier');
    }).toList();

    return SafeArea(
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) => _buildNavItem(
              item['index'] as int,
              item['icon'] as IconData,
              item['label'] as String,
            )).toList(),
          ),
        ),
      ).animate().slideY(begin: 1, duration: 800.ms, curve: Curves.easeOutQuart),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.all(isSelected ? 6.0 : 4.0),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: isSelected ? 24 : 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(isSelected ? 1.0 : 0.7),
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
