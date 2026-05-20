import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/inventory_provider.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';
import '../../models/product.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../dashboard/main_wrapper.dart';

class StockScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const StockScreen({super.key, this.isInsideWrapper = false});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().fetchProducts();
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
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 1, // Inventory/Stock tab
        onTap: (index) {
          if (index != 1) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const MainWrapper()),
            );
          }
        },
      ),
      appBar: AppBar(
        title: const Text('Stoo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: () => context.read<InventoryProvider>().fetchProducts(),
          ),
          const SizedBox(width: 8),
        ],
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
                      _buildStockStats(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Container(
                          decoration: AppTheme.cardDecoration,
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => setState(() {}),
                            style: const TextStyle(color: AppTheme.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Tafuta bidhaa kwenye stoo...',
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
                Consumer<InventoryProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.products.isEmpty) {
                      return const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final products = provider.searchProducts(_searchController.text);
                    
                    // Sort products: low stock first
                    products.sort((a, b) {
                      bool aLow = a.quantity <= (a.minStock ?? 5);
                      bool bLow = b.quantity <= (b.minStock ?? 5);
                      if (aLow && !bLow) return -1;
                      if (!aLow && bLow) return 1;
                      return a.name.compareTo(b.name);
                    });

                    if (products.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 64, color: Colors.white.withOpacity(0.5)),
                              const SizedBox(height: 16),
                              const Text('Hakuna bidhaa stoo', style: TextStyle(color: Colors.white70)),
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
                            final product = products[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildStockItem(product, index),
                            );
                          },
                          childCount: products.length,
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

  Widget _buildStockStats() {
    return Consumer<InventoryProvider>(
      builder: (context, provider, _) {
        final totalItems = provider.products.fold(0.0, (sum, p) => sum + p.quantity);
        final lowStockCount = provider.products.where((p) => p.quantity <= (p.minStock ?? 5)).length;

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Jumla ya Bidhaa',
                  totalItems.toInt().toString(),
                  Icons.inventory_2_rounded,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Bidhaa Chache',
                  lowStockCount.toString(),
                  Icons.warning_amber_rounded,
                  AppTheme.errorColor,
                ),
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: -0.1);
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.onSurfaceSubtle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockItem(Product product, int index) {
    bool lowStock = product.quantity <= (product.minStock ?? 5);
    double progress = (product.quantity / (product.minStock ?? 10)).clamp(0.0, 1.0);
    
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (lowStock ? AppTheme.errorColor : AppTheme.primaryColor).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    lowStock ? Icons.warning_amber_rounded : Icons.inventory_2_rounded,
                    color: lowStock ? AppTheme.errorColor : AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.visible,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppTheme.onSurface,
                        ),
                      ),
                      Text(
                        'SKU: ${product.sku ?? "N/A"}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.onSurfaceSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${product.quantity % 1 == 0 ? product.quantity.toInt() : product.quantity.toStringAsFixed(2)} ${product.unit ?? "Pcs"}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: lowStock ? AppTheme.errorColor : AppTheme.onSurface,
                      ),
                    ),
                    if (lowStock)
                      Text(
                        'Stock Low!',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.errorColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: product.quantity > (product.minStock ?? 5) ? 1.0 : progress,
                backgroundColor: AppTheme.backgroundColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  lowStock ? AppTheme.errorColor : AppTheme.accentColor,
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Thamani: ${CurrencyFormatter.format(product.price * product.quantity)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.onSurfaceSubtle,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                InkWell(
                  onTap: () => _showStockAdjustDialog(product),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.edit_note_rounded, size: 16, color: AppTheme.primaryColor),
                        SizedBox(width: 4),
                        Text(
                          'Badili Stoo',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
  }

  void _showStockAdjustDialog(Product product) {
    final qtyController = TextEditingController(text: product.quantity.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Rekebisha Stoo: ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Kiasi Kipya',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ghairi'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newQty = double.tryParse(qtyController.text);
              if (newQty != null) {
                final success = await context.read<InventoryProvider>().updateProduct(product.id, {
                  'quantity': newQty,
                });
                if (success && mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Stoo imerekebishwa!')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Hifadhi'),
          ),
        ],
      ),
    );
  }
}
