import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/purchase.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/document_preview.dart';
import '../../providers/auth_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../utils/document_items.dart';
import 'create_purchase_screen.dart';

import '../../widgets/custom_bottom_nav.dart';
import '../dashboard/main_wrapper.dart';

class PurchaseScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const PurchaseScreen({super.key, this.isInsideWrapper = false});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final ApiService _apiService = ApiService();
  List<PurchaseOrder> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get('/tenant/purchase_orders');
      final List<dynamic> data = response.data;
      setState(() {
        _orders = data.map((json) => PurchaseOrder.fromJson(json)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Manunuzi (Purchase)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 28),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreatePurchaseOrderScreen()),
              );
              if (mounted) _fetchOrders();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 4, // Mapping to Reports/History or choosing a suitable index
        onTap: (index) {
          if (index != 4) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const MainWrapper()),
            );
          }
        },
      ),
      body: RefreshIndicator(
        onRefresh: _fetchOrders,
        color: AppTheme.primaryColor,
        child: _isLoading && _orders.isEmpty
          ? Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : _orders.isEmpty
            ? _buildEmptyState()
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: _orders.length,
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final order = _orders[index];
                  return _buildOrderCard(order, index);
                },
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shopping_bag_outlined, size: 80, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: 24),
          const Text('Hakuna Manunuzi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
          const SizedBox(height: 12),
          const Text('Anza kwa kuongeza oda mpya ya manunuzi.', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
        ],
      ),
    );
  }

  Widget _buildOrderCard(PurchaseOrder order, int index) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _showOrderPreview(order),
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
                  child: const Icon(Icons.shopping_bag_rounded, color: AppTheme.primaryColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Muuzaji: ${order.supplierName}',
                        style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: (order.status.toLowerCase() == 'completed' ? AppTheme.secondaryColor : AppTheme.primaryColor).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          order.status.toUpperCase(),
                          style: TextStyle(
                            color: order.status.toLowerCase() == 'completed' ? AppTheme.secondaryColor : AppTheme.primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(order.total),
                      style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 17),
                    ),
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

  void _showOrderPreview(PurchaseOrder order) {
    final company = context.read<AuthProvider>().company;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
            const Text('Hati ya Manunuzi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: DocumentPreview(
                  title: 'ORDER SLIP',
                  documentNumber: order.orderNumber,
                  date: order.createdAt.toString().split(' ')[0],
                  company: {
                    'name': company?.name ?? 'DUKA-SALES',
                    'address': company?.address ?? 'Tanzania',
                    'logo': company?.logo,
                  },
                  client: {'name': order.supplierName, 'phone': ''},
                  items: order.items,
                  subtotal: order.total,
                  tax: 0,
                  discount: 0,
                  total: order.total,
                  type: 'PURCHASE',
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
                        onPressed: (order.status == 'ordered' || order.status == 'partial')
                            ? () {
                                Navigator.pop(context);
                                _showReceiveDialog(order);
                              }
                            : null,
                        icon: const Icon(Icons.inventory_2_rounded),
                        label: const Text('POKEA'),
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
    );
  }

  void _showReceiveDialog(PurchaseOrder order) {
    final purchaseProvider = context.read<PurchaseProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.88,
          child: ChangeNotifierProvider.value(
            value: purchaseProvider,
            child: _ReceiveOrderBottomSheet(
              order: order,
              onSuccess: () {
                Navigator.pop(ctx);
                _fetchOrders();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Upokeaji umethibitishwa. Stoo imesasishwa.')),
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiveOrderBottomSheet extends StatefulWidget {
  final PurchaseOrder order;
  final VoidCallback onSuccess;

  const _ReceiveOrderBottomSheet({
    required this.order,
    required this.onSuccess,
  });

  @override
  State<_ReceiveOrderBottomSheet> createState() => _ReceiveOrderBottomSheetState();
}

class _ReceiveOrderBottomSheetState extends State<_ReceiveOrderBottomSheet> {
  late final List<String> _keys;
  late final List<TextEditingController> _qtyControllers;

  static String _remainingText(double remaining) {
    if (remaining <= 0) return '0';
    if (remaining == remaining.roundToDouble()) return remaining.toStringAsFixed(0);
    return remaining.toString();
  }

  @override
  void initState() {
    super.initState();
    _keys = [];
    _qtyControllers = [];
    for (var i = 0; i < widget.order.items.length; i++) {
      final raw = widget.order.items[i];
      final item = raw is Map<String, dynamic>
          ? raw
          : raw is Map
              ? Map<String, dynamic>.from(raw)
              : <String, dynamic>{};
      final key = DocumentItems.purchaseLineReceiveKey(item, i);
      _keys.add(key);
      final ordered = (item['orderedQuantity'] as num?)?.toDouble() ?? 0;
      final received = (item['receivedQuantity'] as num?)?.toDouble() ?? 0;
      final remaining = (ordered - received).clamp(0.0, ordered);
      _qtyControllers.add(TextEditingController(text: _remainingText(remaining)));
    }
  }

  @override
  void dispose() {
    for (final c in _qtyControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.move_to_inbox_rounded, color: AppTheme.primaryColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pokea bidhaa',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.onSurface),
                      ),
                      Text(
                        widget.order.orderNumber,
                        style: const TextStyle(fontSize: 13, color: AppTheme.onSurfaceSubtle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Weka idadi unayopokea kwa kila mstari (unaweza pokea kidogo kidogo).',
              style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: widget.order.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final raw = widget.order.items[index];
                final item = raw is Map<String, dynamic>
                    ? raw
                    : raw is Map
                        ? Map<String, dynamic>.from(raw)
                        : <String, dynamic>{};
                final name = item['productName']?.toString() ?? 'Bidhaa';
                final unit = item['unit']?.toString() ?? 'piece';
                final ordered = (item['orderedQuantity'] as num?)?.toDouble() ?? 0;
                final received = (item['receivedQuantity'] as num?)?.toDouble() ?? 0;
                final remaining = (ordered - received).clamp(0.0, ordered);
                return Container(
                  decoration: AppTheme.cardDecoration,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppTheme.onSurface),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _chip('Oda: ${ordered == ordered.roundToDouble() ? ordered.toStringAsFixed(0) : ordered} $unit'),
                          _chip('Imepokelewa: ${received == received.roundToDouble() ? received.toStringAsFixed(0) : received}'),
                          _chip(
                            'Baki: ${remaining == remaining.roundToDouble() ? remaining.toStringAsFixed(0) : remaining}',
                            emphasized: remaining > 0,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _qtyControllers[index],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Idadi ya kupokea',
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.6),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Consumer<PurchaseProvider>(
            builder: (context, provider, _) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  SwitchListTile(
                    value: provider.autoCreateProductsOnReceive,
                    onChanged: provider.setAutoCreateProductsOnReceive,
                    title: const Text(
                      'Unda bidhaa kiotomatiki ikiwa hazipo kwenye stoo',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    subtitle: const Text(
                      'Muhimu ikiwa muuzaji alituma SKU ambayo haijasajiliwa.',
                      style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle),
                    ),
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppTheme.primaryColor,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: provider.isLoading
                          ? null
                          : () async {
                              final payload = <String, dynamic>{};
                              for (var i = 0; i < _keys.length; i++) {
                                payload[_keys[i]] = double.tryParse(_qtyControllers[i].text) ?? 0;
                              }
                              final ok = await provider.receiveOrderItems(widget.order.id, payload);
                              if (!context.mounted) return;
                              if (ok) {
                                widget.onSuccess();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(provider.error ?? 'Imeshindwa kupokea bidhaa'),
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: provider.isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Thibitisha upokeaji', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, {bool emphasized = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: emphasized ? AppTheme.secondaryColor.withOpacity(0.15) : AppTheme.primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: emphasized ? AppTheme.secondaryColor : AppTheme.onSurfaceSubtle,
        ),
      ),
    );
  }
}
