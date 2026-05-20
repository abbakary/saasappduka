import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';
import '../../models/product.dart';
import '../../models/company.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../dashboard/main_wrapper.dart';
import 'category_screen.dart';

class InventoryScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const InventoryScreen({super.key, this.isInsideWrapper = false});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().fetchProducts();
      context.read<CategoryProvider>().fetchCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildInventoryStats() {
    return Consumer<InventoryProvider>(
      builder: (context, provider, _) {
        final totalValue = provider.products.fold(0.0, (sum, p) => sum + (p.price * p.quantity));
        final lowStockCount = provider.products.where((p) => p.quantity < 5).length;

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Thamani ya Stoo',
                  CurrencyFormatter.format(totalValue),
                  Icons.account_balance_wallet_rounded,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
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

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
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
              Text(label, style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: label.contains('Thamani') ? 14 : 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Consumer<CategoryProvider>(
      builder: (context, provider, _) {
        if (provider.categories.isEmpty) return const SizedBox.shrink();
        
        return Container(
          height: 50,
          margin: const EdgeInsets.only(bottom: 16),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: provider.categories.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isAll = index == 0;
              final category = isAll ? null : provider.categories[index - 1];
              final isSelected = isAll 
                  ? _selectedCategoryId == null 
                  : _selectedCategoryId == category?.id;

              return FilterChip(
                selected: isSelected,
                label: Text(isAll ? 'Zote' : category!.name),
                onSelected: (selected) {
                  setState(() {
                    _selectedCategoryId = isAll ? null : category?.id;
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index != 1) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const MainWrapper()),
            );
          }
        },
      ),
      appBar: AppBar(
        title: const Text('Bidhaa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          if (context.read<AuthProvider>().user?.role != 'cashier') ...[
            IconButton(
              icon: const Icon(Icons.category_outlined, color: Colors.white, size: 24),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoryScreen())),
              tooltip: 'Makundi',
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 28),
              onPressed: () => _showProductDialog(),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildInventoryStats(),
          _buildCategoryChips(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Container(
              decoration: AppTheme.cardDecoration,
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() {}),
                style: const TextStyle(color: AppTheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Tafuta bidhaa...',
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
          Expanded(
            child: Consumer<InventoryProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.products.isEmpty) {
                  return _buildLoadingList();
                }

                final products = provider.searchProducts(_searchController.text).where((p) {
                  if (_selectedCategoryId == null) return true;
                  return p.categoryId == _selectedCategoryId;
                }).toList();

                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.onSurfaceSubtle.withOpacity(0.1)),
                          ),
                          child: Icon(Icons.inventory_2_outlined, size: 64, color: Colors.white.withOpacity(0.5)),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Hakuna bidhaa zilizopatikana',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ).animate().fadeIn();
                }

                return RefreshIndicator(
                  onRefresh: provider.fetchProducts,
                  backgroundColor: AppTheme.surfaceColor,
                  color: AppTheme.primaryColor,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: products.length,
                    physics: const BouncingScrollPhysics(),
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _buildProductCard(product, index);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product, int index) {
    bool lowStock = product.quantity < 5;
    
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: context.read<AuthProvider>().user?.role == 'cashier' 
            ? null 
            : () => _showProductDialog(product: product),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: (lowStock ? AppTheme.errorColor : AppTheme.primaryColor).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    lowStock ? Icons.warning_amber_rounded : Icons.inventory_2_rounded, 
                    color: lowStock ? AppTheme.errorColor : AppTheme.primaryColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppTheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'SKU: ${product.sku ?? "N/A"}',
                              style: const TextStyle(fontSize: 11, color: AppTheme.onSurfaceSubtle),
                            ),
                          ),
                          Text(
                            '${product.quantity % 1 == 0 ? product.quantity.toInt() : product.quantity.toStringAsFixed(2)} ${product.unit ?? "Pcs"}',
                            style: TextStyle(
                              color: lowStock ? AppTheme.errorColor : AppTheme.accentColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      CurrencyFormatter.format(product.price),
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceSubtle, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, curve: Curves.easeOutQuad);
  }

  void _showProductDialog({Product? product}) {
    final nameController = TextEditingController(text: product?.name);
    final skuController = TextEditingController(text: product?.sku);
    final costController = TextEditingController(text: product?.costPrice?.toString() ?? '0.0');
    final priceController = TextEditingController(text: product?.price.toString());
    final qtyController = TextEditingController(text: product?.quantity.toString());
    final unitController = TextEditingController(text: product?.unit ?? 'Pcs');
    String? selectedCategoryId = product?.categoryId;

    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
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
                  product == null ? 'Ongeza Bidhaa' : 'Badili Bidhaa',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                ),
                if (product?.qrCode != null) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          base64Decode(product!.qrCode!.split(',').last),
                          width: 150,
                          height: 150,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.qr_code_2_rounded, size: 100, color: AppTheme.onSurfaceSubtle),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _buildField('Jina la Bidhaa', nameController, Icons.label_outline_rounded),
                const SizedBox(height: 16),
                _buildCategoryDropdown(context, selectedCategoryId, (val) => setModalState(() => selectedCategoryId = val)),
                const SizedBox(height: 16),
                _buildField('SKU / Barcode', skuController, Icons.qr_code_rounded),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildField('Gharama (Cost)', costController, Icons.payments_outlined, isNumber: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildField('Bei (Tsh)', priceController, Icons.sell_outlined, isNumber: true)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildField('Kiasi', qtyController, Icons.inventory_rounded, isNumber: true),
                const SizedBox(height: 16),
                _buildField('Kipimo (Mfano: Pcs, Kg)', unitController, Icons.scale_rounded),
                const SizedBox(height: 32),
                Row(
                  children: [
                    if (product != null) ...[
                      IconButton(
                        onPressed: isSaving ? null : () async {
                          setModalState(() => isSaving = true);
                          final success = await context.read<InventoryProvider>().deleteProduct(product.id);
                          if (success && mounted) Navigator.pop(context);
                          else if (mounted) setModalState(() => isSaving = false);
                        },
                        icon: isSaving 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.errorColor))
                          : const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.errorColor.withOpacity(0.1),
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    Expanded(
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: isSaving ? null : AppTheme.primaryGradient,
                          color: isSaving ? AppTheme.onSurfaceSubtle.withOpacity(0.2) : null,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: isSaving ? [] : [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: isSaving ? null : () async {
                            final data = {
                              'name': nameController.text,
                              'sku': skuController.text,
                              'cost_price': double.tryParse(costController.text) ?? 0.0,
                              'selling_price': double.tryParse(priceController.text) ?? 0.0,
                              'quantity': double.tryParse(qtyController.text) ?? 0.0,
                              'unit': unitController.text,
                              'category_id': selectedCategoryId,
                            };
                            
                            setModalState(() => isSaving = true);
                            
                            // Infer business type from company and category
                            String? businessType;
                            try {
                              final authProvider = Provider.of<AuthProvider>(context, listen: false);
                              final companyTypes = authProvider.company?.types;
                              if (companyTypes != null && companyTypes.isNotEmpty) {
                                if (companyTypes.length == 1) {
                                  businessType = companyTypes.first;
                                } else {
                                  // Multi-type: try to infer from selected category
                                  if (selectedCategoryId != null) {
                                    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
                                    final category = categoryProvider.categories.firstWhere((c) => c.id == selectedCategoryId);
                                    final nameUpper = category.name.toUpperCase();
                                    if (nameUpper.contains('(PHARMACY)')) businessType = 'pharmacy';
                                    else if (nameUpper.contains('(RETAIL)')) businessType = 'retail';
                                    else if (nameUpper.contains('(BUILDING)')) businessType = 'building';
                                    else if (nameUpper.contains('(WHOLESALE)')) businessType = 'wholesale';
                                    else businessType = companyTypes.first; // fallback
                                  } else {
                                    businessType = companyTypes.first;
                                  }
                                }
                              }
                            } catch (e) {
                              // Ignore, will default to null
                            }
                            if (businessType != null) {
                              data['business_type'] = businessType;
                            }

                            bool success;
                            if (product == null) {
                              success = await context.read<InventoryProvider>().addProduct(data);
                            } else {
                              success = await context.read<InventoryProvider>().updateProduct(product.id, data);
                            }

                            if (success && mounted) {
                              Navigator.pop(context);
                            } else if (mounted) {
                              setModalState(() => isSaving = false);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          child: isSaving 
                            ? const SizedBox(
                                height: 24, 
                                width: 24, 
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : Text(
                                product == null ? 'ONGEZA BIDHAA' : 'HIFADHI MABADILIKO',
                                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1),
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(BuildContext context, String? selectedValue, Function(String?) onChanged) {
    return Consumer<CategoryProvider>(
      builder: (context, provider, _) {
        return Column(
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
                        value: selectedValue,
                        hint: const Text('Chagua kundi', style: TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 14)),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.category_outlined, color: AppTheme.primaryColor, size: 20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                        items: provider.categories.map((cat) => DropdownMenuItem(
                          value: cat.id,
                          child: Text(cat.name, style: const TextStyle(color: AppTheme.onSurface, fontWeight: FontWeight.w600)),
                        )).toList(),
                        onChanged: onChanged,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.primaryColor),
                        dropdownColor: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(16),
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
                    padding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showQuickCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.backgroundColor,
        title: const Text('Kundi Jipya', style: TextStyle(color: AppTheme.onSurface, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          style: const TextStyle(color: AppTheme.onSurface),
          decoration: const InputDecoration(
            hintText: 'Jina la kundi...',
            hintStyle: TextStyle(color: AppTheme.onSurfaceSubtle),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('GHAIRI', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final success = await context.read<CategoryProvider>().createCategory(nameController.text);
                if (success && mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('HIFADHI', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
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
            keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            style: const TextStyle(color: AppTheme.onSurface, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingList() {
    return Shimmer.fromColors(
      baseColor: AppTheme.surfaceColor,
      highlightColor: AppTheme.surfaceColor.withOpacity(0.5),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 6,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            height: 90,
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
      ),
    );
  }
}
