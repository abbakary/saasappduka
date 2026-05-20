import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/supplier_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/product.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';

class CreatePurchaseOrderScreen extends StatefulWidget {
  const CreatePurchaseOrderScreen({super.key});

  @override
  State<CreatePurchaseOrderScreen> createState() => _CreatePurchaseOrderScreenState();
}

class _CreatePurchaseOrderScreenState extends State<CreatePurchaseOrderScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().fetchProducts();
      context.read<SupplierProvider>().fetchSuppliers();
      context.read<CategoryProvider>().fetchCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final purchaseProvider = context.watch<PurchaseProvider>();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Ingiza Stoo (Purchase)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 28),
                onPressed: () => _showCart(),
              ),
              if (purchaseProvider.cart.isNotEmpty)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppTheme.secondaryColor, shape: BoxShape.circle),
                    child: Text(
                      '${purchaseProvider.cart.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: AppTheme.cardDecoration,
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) => setState(() {}),
                          style: const TextStyle(color: AppTheme.onSurface),
                          decoration: InputDecoration(
                            hintText: 'Tafuta bidhaa...',
                            prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryColor),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildSupplierSelector(),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                    ),
                    child: InkWell(
                      onTap: _showNewProductDialog,
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_box_rounded, color: AppTheme.primaryColor, size: 22),
                            const SizedBox(width: 10),
                            const Text(
                              'BIDHAA MPYA (Add New Product)',
                              style: TextStyle(
                                color: AppTheme.primaryColor, 
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<InventoryProvider>(
              builder: (context, provider, _) {
                final products = provider.searchProducts(_searchController.text);
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _buildProductItem(product);
                  },
                );
              },
            ),
          ),
          _buildCheckoutBar(),
        ],
      ),
    );
  }

  Widget _buildSupplierSelector() {
    final purchaseProvider = context.watch<PurchaseProvider>();
    return Container(
      decoration: AppTheme.cardDecoration,
      child: InkWell(
        onTap: _showSupplierPicker,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.business_rounded, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                purchaseProvider.selectedSupplier?.name ?? 'Muuzaji',
                style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.primaryColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showSupplierPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Text('Chagua Muuzaji', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
            ),
            Expanded(
              child: Consumer<SupplierProvider>(
                builder: (context, provider, _) => ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: provider.suppliers.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final supplier = provider.suppliers[index];
                    return Container(
                      decoration: AppTheme.cardDecoration,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () {
                            context.read<PurchaseProvider>().selectSupplier(supplier);
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.business_rounded, color: AppTheme.primaryColor, size: 24),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 15)),
                                      Text(supplier.phone ?? 'Hakuna namba', style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceSubtle),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductItem(Product product) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => _showAddToCartDialog(product),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.05),
                  ),
                  child: Center(
                    child: Icon(Icons.inventory_2_outlined, size: 48, color: AppTheme.primaryColor.withOpacity(0.5)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Stoo: ${product.quantity == product.quantity.roundToDouble() ? product.quantity.toStringAsFixed(0) : product.quantity.toStringAsFixed(2)} ${product.unit ?? 'pcs'}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded, size: 16, color: AppTheme.primaryColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().scale(duration: 200.ms, curve: Curves.easeOutQuad);
  }

  void _showAddToCartDialog(Product product) {
    final qtyController = TextEditingController(text: '1');
    final costController = TextEditingController(
      text: (product.costPrice != null && product.costPrice! > 0)
          ? product.costPrice!.toString()
          : '',
    );
    final sellController = TextEditingController(
      text: product.price > 0 ? product.price.toString() : '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.onSurfaceSubtle.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Nunua ${product.name}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                ),
                child: Text(
                  'Stoo sasa: ${product.quantity == product.quantity.roundToDouble() ? product.quantity.toStringAsFixed(0) : product.quantity.toStringAsFixed(2)} ${product.unit ?? 'pcs'} · SKU ${product.sku ?? '—'}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.onSurface),
                ),
              ),
              const SizedBox(height: 24),
              _buildField('Idadi (Quantity)', qtyController, Icons.add_shopping_cart_rounded, isNumber: true),
              const SizedBox(height: 16),
              _buildField('Bei ya Kununulia (Cost)', costController, Icons.payments_outlined, isNumber: true),
              const SizedBox(height: 16),
              _buildField('Bei ya Kuuza (Selling)', sellController, Icons.sell_outlined, isNumber: true),
              const SizedBox(height: 8),
              Text(
                'Bei ya kuuza ni ya maelezo kwenye oda; mfumo utasasisha bei wakati wa upokeaji ikiwa muunganisho unaruhusu.',
                style: TextStyle(fontSize: 11, color: AppTheme.onSurfaceSubtle.withOpacity(0.9), height: 1.35),
              ),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    final qty = double.tryParse(qtyController.text) ?? 0;
                    final cost = double.tryParse(costController.text);
                    final sell = double.tryParse(sellController.text);
                    if (qty <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Weka idadi sahihi (zaidi ya 0)')),
                      );
                      return;
                    }
                    if (cost == null || cost < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Weka bei ya kununulia sahihi')),
                      );
                      return;
                    }
                    context.read<PurchaseProvider>().addToCart(
                          product,
                          cost,
                          qty,
                          sellingPrice: sell ?? product.price,
                        );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: const Text('ONGEZA KWENYE ORODHA'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
        const SizedBox(height: 10),
        Container(
          decoration: AppTheme.cardDecoration,
          child: TextField(
            controller: controller,
            keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            style: const TextStyle(color: AppTheme.onSurface, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 22),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              hintText: 'Weka ${label.toLowerCase()}',
              hintStyle: TextStyle(color: AppTheme.onSurfaceSubtle.withOpacity(0.4), fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }

  void _showPurchaseConfirmSheet() {
    final purchaseProvider = context.read<PurchaseProvider>();
    if (purchaseProvider.selectedSupplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chagua muuzaji kwanza'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (purchaseProvider.cart.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Consumer<PurchaseProvider>(
            builder: (context, provider, _) => Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thibitisha manunuzi',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.business_rounded, size: 18, color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              provider.selectedSupplier!.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryColor),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: provider.cart.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = provider.cart[index];
                      final p = item['product'] as Product;
                      final qty = (item['quantity'] as num).toDouble();
                      final cost = (item['cost_price'] as num).toDouble();
                      final sell = (item['selling_price'] as num?)?.toDouble() ?? p.price;
                      final unit = (item['unit'] ?? p.unit ?? 'pcs').toString();
                      final line = qty * cost;
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.cardDecoration,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 6),
                                  Text(
                                    '$qty $unit × ${CurrencyFormatter.format(cost)}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle),
                                  ),
                                  Text(
                                    'Kuuza: ${CurrencyFormatter.format(sell)}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.secondaryColor, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(line),
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppTheme.onSurface),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                  child: Row(
                    children: [
                      const Text('Jumla', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Spacer(),
                      Text(
                        CurrencyFormatter.format(provider.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: SafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Text('RUDI'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withOpacity(0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: provider.isLoading
                                  ? null
                                  : () async {
                                      final success = await provider.submitOrder();
                                      if (!context.mounted) return;
                                      Navigator.pop(context);
                                      if (success) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Oda imehifadhiwa!'),
                                            backgroundColor: AppTheme.secondaryColor,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                        context.read<InventoryProvider>().fetchProducts();
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(provider.error ?? 'Hitilafu'),
                                            backgroundColor: AppTheme.errorColor,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: provider.isLoading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text('THIBITISHA NA TUMA', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildCheckoutBar() {
    final purchaseProvider = context.watch<PurchaseProvider>();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Jumla ya Gharama', style: TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12, fontWeight: FontWeight.w500)),
                  Text(
                    CurrencyFormatter.format(purchaseProvider.total),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.secondaryColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: purchaseProvider.cart.isEmpty || purchaseProvider.isLoading
                      ? null
                      : () => _showPurchaseConfirmSheet(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: const Text('HIFADHI MANUNUZI'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Consumer<PurchaseProvider>( 
            builder: (context, provider, _) => Column(
              children: [
                const SizedBox(height: 12),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      const Text(
                        'Orodha ya Manunuzi',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: provider.cart.isEmpty ? null : () => _showClearOptions(provider),
                        icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                        label: const Text('FUTA', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: provider.cart.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_cart_outlined, size: 64, color: AppTheme.onSurfaceSubtle.withOpacity(0.3)),
                              const SizedBox(height: 16),
                              const Text('Orodha ni tupu', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: provider.cart.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = provider.cart[index];
                            final product = item['product'] as Product;
                            return Container(
                              decoration: AppTheme.cardDecoration,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.inventory_2_outlined, color: AppTheme.primaryColor, size: 20),
                                ),
                                title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item['quantity']} ${item['unit'] ?? product.unit ?? 'pcs'} × ${CurrencyFormatter.format(item['cost_price'])}',
                                      style: const TextStyle(color: AppTheme.secondaryColor, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      'Kuuza: ${CurrencyFormatter.format((item['selling_price'] as num?)?.toDouble() ?? product.price)}',
                                      style: TextStyle(fontSize: 11, color: AppTheme.onSurfaceSubtle.withOpacity(0.95)),
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
                                  onPressed: () => provider.removeFromCart(index),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      const Text('Jumla Kuu:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.onSurface)),
                      const Spacer(),
                      Text(
                        CurrencyFormatter.format(provider.total),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.secondaryColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNewProductDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _NewProductSheet(
        onSaved: (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Bidhaa imeundwa na imeongezwa kwenye oda.')),
            );
          }
        },
      ),
    );
  }

  void _showClearOptions(PurchaseProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Futa nini?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Unaweza kufuta mistari ya oda pekee, au kuanza upya session nzima.',
                  style: TextStyle(fontSize: 13, color: AppTheme.onSurfaceSubtle),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.remove_shopping_cart_rounded, color: AppTheme.errorColor),
                  title: const Text('Futa bidhaa kwenye oda pekee'),
                  subtitle: const Text('Muuzaji atabaki vilevile'),
                  onTap: () {
                    provider.clearCart();
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restart_alt_rounded, color: AppTheme.errorColor),
                  title: const Text('Anza session upya'),
                  subtitle: const Text('Futa oda pamoja na muuzaji uliyechagua'),
                  onTap: () {
                    provider.resetPurchaseSession();
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewProductSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSaved;
  const _NewProductSheet({required this.onSaved});

  @override
  State<_NewProductSheet> createState() => _NewProductSheetState();
}

class _NewProductSheetState extends State<_NewProductSheet> {
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _priceController = TextEditingController();
  final _costController = TextEditingController();
  final _qtyController = TextEditingController(text: '0');
  final _poQtyController = TextEditingController(text: '1');
  String? _selectedCategoryId;
  String _selectedUnit = 'piece';

  static const _unitChoices = <String>[
    'piece',
    'box',
    'pack',
    'kg',
    'g',
    'ton',
    'tan',
    'liter',
    'ml',
    'meter',
    'cm',
    'strip',
    'dozen',
    'bottle',
    'tin',
    'sachet',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CategoryProvider>().fetchCategories();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _qtyController.dispose();
    _poQtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 24),
            const Text('Bidhaa Mpya', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
            const SizedBox(height: 24),
            _buildField('Jina la Bidhaa', _nameController, Icons.label_outline_rounded),
            const SizedBox(height: 16),
            _buildCategoryDropdown(),
            const SizedBox(height: 16),
            _buildUnitDropdown(),
            const SizedBox(height: 16),
            _buildField('SKU / Barcode', _skuController, Icons.qr_code_rounded),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildField('Gharama (Cost)', _costController, Icons.payments_outlined, isNumber: true)),
                const SizedBox(width: 16),
                Expanded(child: _buildField('Bei ya Kuuza', _priceController, Icons.sell_outlined, isNumber: true)),
              ],
            ),
            const SizedBox(height: 16),
            _buildField('Stoo ya kuanzia (kwenye mfumo)', _qtyController, Icons.inventory_rounded, isNumber: true),
            const SizedBox(height: 8),
            Text(
              'Idadi hii ni stoo ya kifunguo baada ya bidhaa kuundwa.',
              style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle.withOpacity(0.9)),
            ),
            const SizedBox(height: 16),
            _buildField('Idadi kwenye oda hii (kutoka muuzaji)', _poQtyController, Icons.add_shopping_cart_rounded, isNumber: true),
            const SizedBox(height: 8),
            Text(
              'Huenda iwe tofauti na stoo ya kuanzia ikiwa bado hujapokea bidhaa zote.',
              style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle.withOpacity(0.9)),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chagua kundi la bidhaa')),
                    );
                    return;
                  }
                  if (_nameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Weka jina la bidhaa')),
                    );
                    return;
                  }
                  final id = DateTime.now().millisecondsSinceEpoch.toString();
                  final sku = _skuController.text.trim().isEmpty ? 'SKU-$id' : _skuController.text.trim();
                  final payload = {
                    'id': id,
                    'category_id': _selectedCategoryId,
                    'sku': sku,
                    'name': _nameController.text.trim(),
                    'unit': _selectedUnit,
                    'cost_price': double.tryParse(_costController.text) ?? 0.0,
                    'selling_price': double.tryParse(_priceController.text) ?? 0.0,
                    'quantity': double.tryParse(_qtyController.text) ?? 0.0,
                    'min_stock': 5.0,
                    'is_active': true,
                  };

                  final product = await context.read<InventoryProvider>().createProduct(payload);
                  if (product != null && mounted) {
                    final cost = double.tryParse(_costController.text) ?? 0.0;
                    var orderQty = double.tryParse(_poQtyController.text) ?? 1.0;
                    if (orderQty <= 0) orderQty = 1.0;
                    final sell = double.tryParse(_priceController.text) ?? product.price;
                    context.read<PurchaseProvider>().addToCart(
                      product,
                      cost,
                      orderQty,
                      sellingPrice: sell,
                    );
                    widget.onSaved(payload);
                    Navigator.pop(context);
                  } else if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Imeshindwa kuunda bidhaa')),
                    );
                  }
                },
                child: const Text('HIFADHI NA ONGEZA KWENYE ODA'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kipimo / Unit',
          style: TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: AppTheme.cardDecoration,
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<String>(
              value: _selectedUnit,
              decoration: const InputDecoration(border: InputBorder.none),
              items: _unitChoices
                  .map(
                    (u) => DropdownMenuItem(
                      value: u,
                      child: Text(u, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedUnit = v ?? 'piece'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Consumer<CategoryProvider>(
      builder: (context, provider, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kundi / Category', style: TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.cardDecoration,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategoryId,
                      hint: const Text('Chagua kundi'),
                      items: provider.categories.map((cat) => DropdownMenuItem(value: cat.id, child: Text(cat.name))).toList(),
                      onChanged: (val) => setState(() => _selectedCategoryId = val),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _showQuickCategoryDialog(context),
                icon: const Icon(Icons.add_rounded, color: AppTheme.primaryColor),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showQuickCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kundi Jipya'),
        content: TextField(controller: nameController, decoration: const InputDecoration(hintText: 'Jina la kundi...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('GHAIRI')),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final success = await context.read<CategoryProvider>().createCategory(nameController.text);
                if (success && mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('HIFADHI'),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          decoration: AppTheme.cardDecoration,
          child: TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
}
