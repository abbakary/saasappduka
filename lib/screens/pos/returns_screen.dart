import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../providers/pos_provider.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';
import '../../models/transaction.dart' as model;

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  final _searchController = TextEditingController();
  String _tab = 'process';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<POSProvider>().fetchSales();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text(
          'Marejesho (Returns)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => context.read<POSProvider>().fetchSales(),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: 'Sasisha',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              children: [
                _buildTabs(),
                const SizedBox(height: 12),
                Container(
                  decoration: AppTheme.cardDecoration,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: AppTheme.onSurface),
                    decoration: const InputDecoration(
                      hintText: 'Tafuta namba ya muamala au mteja...',
                      prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primaryColor),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<POSProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.sales.isEmpty && provider.returnsList.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.primaryColor),
                  );
                }

                final query = _searchController.text.trim().toLowerCase();
                if (_tab == 'process') {
                  final eligible = provider.sales.where((t) {
                    if (t.status != 'completed') return false;
                    final matches = t.transactionNumber.toLowerCase().contains(query) ||
                        (t.customerName?.toLowerCase().contains(query) ?? false);
                    return matches;
                  }).toList();

                  if (eligible.isEmpty) {
                    return _emptyState(
                      icon: Icons.assignment_return_rounded,
                      title: 'Hakuna mauzo yanayofaa',
                      subtitle: 'Mauzo yaliyokamilika yataonekana hapa.',
                    );
                  }

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: eligible.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _buildSaleCard(eligible[index], index),
                    ),
                  );
                }

                final returns = provider.returnsList.where((t) {
                  final matches = t.transactionNumber.toLowerCase().contains(query) ||
                      (t.customerName?.toLowerCase().contains(query) ?? false);
                  return matches;
                }).toList();

                if (returns.isEmpty) {
                  return _emptyState(
                    icon: Icons.history_rounded,
                    title: 'Hakuna marejesho bado',
                    subtitle: 'Marejesho yaliyokamilika yataonekana hapa.',
                  );
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: returns.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildReturnCard(returns[index], index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        Expanded(
          child: _tabButton(
            label: 'Chakata',
            icon: Icons.assignment_return_rounded,
            active: _tab == 'process',
            onTap: () => setState(() => _tab = 'process'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _tabButton(
            label: 'Historia',
            icon: Icons.history_rounded,
            active: _tab == 'history',
            onTap: () => setState(() => _tab = 'history'),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _tabButton({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryColor.withOpacity(0.12) : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? AppTheme.primaryColor.withOpacity(0.35) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: active ? AppTheme.primaryColor : AppTheme.onSurfaceSubtle),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: active ? AppTheme.primaryColor : AppTheme.onSurfaceSubtle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleCard(model.Transaction txn, int index) {
    final formattedDate = DateFormat('dd MMM yyyy • HH:mm').format(txn.createdAt);
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openReturnSheet(txn),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.receipt_long_rounded, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        txn.transactionNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.onSurface,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$formattedDate\n${txn.customerName ?? "Walk-in"}',
                        style: const TextStyle(
                          color: AppTheme.onSurfaceSubtle,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(txn.total),
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: const [
                            Icon(Icons.assignment_return_rounded, color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text('RUDISHA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 40).ms).slideX(begin: 0.08);
  }

  Widget _buildReturnCard(model.Transaction txn, int index) {
    final formattedDate = DateFormat('dd MMM yyyy • HH:mm').format(txn.createdAt);
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.assignment_return_rounded, color: AppTheme.errorColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txn.transactionNumber,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$formattedDate\n${txn.customerName ?? "Walk-in"}',
                    style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              CurrencyFormatter.format(txn.total),
              style: const TextStyle(
                color: AppTheme.errorColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 40).ms).slideX(begin: 0.08);
  }

  Widget _emptyState({required IconData icon, required String title, required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: AppTheme.onSurfaceSubtle.withOpacity(0.35)),
            ),
            const SizedBox(height: 18),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.onSurfaceSubtle)),
          ],
        ),
      ),
    );
  }

  void _openReturnSheet(model.Transaction txn) {
    final reasonController = TextEditingController();
    String refundMethod = txn.paymentMethod;
    final provider = context.read<POSProvider>();
    final previousReturns = provider.returnsList.where((r) {
      return r.items.any((i) => i.originalTransactionNumber == txn.transactionNumber);
    }).toList();
    final returnedByKey = <String, double>{};
    for (final ret in previousReturns) {
      for (final item in ret.items) {
        final key = item.returnKey;
        if (key.isEmpty) continue;
        returnedByKey[key] = (returnedByKey[key] ?? 0) + item.quantity;
      }
    }

    final Map<String, num> qtys = {
      for (final item in txn.items)
        if (item.returnKey.isNotEmpty) item.returnKey: 0,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.86,
          ),
          decoration: const BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Rudisha: ${txn.transactionNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.onSurface),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      _sectionTitle('Njia ya Kurudisha Pesa'),
                      const SizedBox(height: 8),
                      Container(
                        decoration: AppTheme.cardDecoration,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: refundMethod.isEmpty ? 'cash' : refundMethod,
                            items: const [
                              DropdownMenuItem(value: 'cash', child: Text('Cash')),
                              DropdownMenuItem(value: 'mobile_money', child: Text('Mobile money')),
                              DropdownMenuItem(value: 'card', child: Text('Card')),
                              DropdownMenuItem(value: 'credit', child: Text('Credit')),
                            ],
                            onChanged: (v) => setSheetState(() => refundMethod = v ?? 'cash'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _sectionTitle('Chagua Bidhaa'),
                      const SizedBox(height: 10),
                      ...txn.items.map((item) {
                        final key = item.returnKey;
                        final alreadyReturned = returnedByKey[key] ?? 0;
                        final maxReturnable = (item.quantity - alreadyReturned).clamp(0, item.quantity);
                        final current = qtys[key] ?? 0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            decoration: AppTheme.cardDecoration,
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Iliuzwa: ${item.quantity} • Imerudishwa: ${alreadyReturned.toStringAsFixed(0)} • Inaweza kurudishwa: ${maxReturnable.toStringAsFixed(0)}',
                                        style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: current <= 0
                                          ? null
                                          : () => setSheetState(() => qtys[key] = (current - 1)),
                                      icon: const Icon(Icons.remove_circle_outline_rounded),
                                    ),
                                    SizedBox(
                                      width: 34,
                                      child: Center(
                                        child: Text(
                                          '${current.toInt()}',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: key.isEmpty || maxReturnable <= 0 || current >= maxReturnable
                                          ? null
                                          : () => setSheetState(() => qtys[key] = (current + 1)),
                                      icon: const Icon(Icons.add_circle_outline_rounded),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      _sectionTitle('Sababu (hiari)'),
                      const SizedBox(height: 8),
                      Container(
                        decoration: AppTheme.cardDecoration,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: reasonController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            hintText: 'Andika sababu ya marejesho...',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                  child: Consumer<POSProvider>(
                    builder: (context, provider, _) => Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: provider.isLoading ? null : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              side: BorderSide(color: Colors.grey.withOpacity(0.25)),
                            ),
                            child: const Text('GHAIRI'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withOpacity(0.28),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: provider.isLoading
                                  ? null
                                  : () async {
                                      final selected = qtys.entries.where((e) => (e.value) > 0).toList();
                                      if (selected.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Chagua angalau bidhaa 1.')),
                                        );
                                        return;
                                      }

                                      final ok = await context.read<POSProvider>().processReturn(
                                            original: txn,
                                            returnQtys: qtys,
                                            reason: reasonController.text.trim().isEmpty ? null : reasonController.text.trim(),
                                            refundMethod: refundMethod,
                                          );
                                      if (!mounted) return;
                                      if (ok) {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Marejesho yamekamilika!'),
                                            backgroundColor: AppTheme.primaryColor,
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(provider.error ?? 'Imeshindikana')),
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: provider.isLoading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text(
                                      'KAMILISHA',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: AppTheme.onSurface,
        fontSize: 13,
      ),
    );
  }
}

