import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/language_provider.dart';
import '../../models/product.dart';
import '../../utils/theme.dart';
import '../../utils/constants.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/document_preview.dart';
import '../../widgets/ad_banner.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../services/report_service.dart';
import '../../utils/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../dashboard/main_wrapper.dart';

class PosScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const PosScreen({super.key, this.isInsideWrapper = false});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _searchController = TextEditingController();

  AppLocalizations get tr => AppLocalizations(context.read<LanguageProvider>().isSwahili);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().fetchProducts();
      context.read<CustomerProvider>().fetchCustomers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final posProvider = context.watch<POSProvider>();
    final tr = context.tr;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          if (index != 0) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const MainWrapper()),
            );
          }
        },
      ),
      appBar: AppBar(
        title: Text(tr.t('posTitle'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () {
            if (widget.isInsideWrapper) {
              MainWrapperScope.maybeOf(context)?.setPage(2);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_rounded, color: Colors.white),
                onPressed: () => _showCart(),
              ),
              if (posProvider.cart.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Text(
                      '${posProvider.cart.length}',
                      style: const TextStyle(color: AppTheme.primaryColor, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ).animate().shake(),
            ],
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
                const SliverToBoxAdapter(
                  child: AdBanner(placement: 'pos'),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: AppTheme.cardDecoration,
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) => setState(() {}),
                              style: const TextStyle(color: AppTheme.onSurface),
                              decoration: InputDecoration(
                                hintText: tr.t('searchProducts'),
                                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryColor),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.qr_code_scanner_rounded, color: AppTheme.primaryColor),
                                  onPressed: _openScanner,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildCustomerSelector(),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: -0.1),
                ),
                Consumer<InventoryProvider>(
                  builder: (context, provider, _) {
                    final products = provider.searchProducts(_searchController.text);
                    
                    if (products.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off_rounded, size: 64, color: AppTheme.onSurfaceSubtle.withOpacity(0.3)),
                              const SizedBox(height: 16),
                              Text(tr.t('productNotFound'), style: TextStyle(color: AppTheme.onSurfaceSubtle)),
                            ],
                          ),
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.85,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final product = products[index];
                            return _buildProductItem(product, index);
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
          _buildCheckoutBar(),
          if (widget.isInsideWrapper) const SizedBox(height: 100),
        ],
      ),
    );
  }

  void _openScanner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(tr.t('scanQrBarcode'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: MobileScanner(
                    onDetect: (capture) async {
                      final List<Barcode> barcodes = capture.barcodes;
                      if (barcodes.isNotEmpty) {
                        final String code = barcodes.first.rawValue ?? "";
                        if (code.isNotEmpty) {
                          Navigator.pop(context);
                          final product = await context.read<POSProvider>().scanProduct(code);
                          if (mounted) {
                            if (product != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${tr.t('addedToCart')}: ${product.name}'),
                                  backgroundColor: AppTheme.secondaryColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            } else {
                              final error = context.read<POSProvider>().error;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(error ?? tr.t('notFound')),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            }
                          }
                        }
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(tr.t('scanHint'), style: TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSelector() {
    final posProvider = context.watch<POSProvider>();
    return Container(
      decoration: AppTheme.cardDecoration,
      child: InkWell(
        onTap: _showCustomerPicker,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.person_rounded, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                posProvider.selectedCustomer?.name ?? tr.t('customer'),
                style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.primaryColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showCustomerPicker() {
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
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(tr.t('selectCustomer'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
            ),
            Expanded(
              child: Consumer<CustomerProvider>(
                builder: (context, provider, _) => ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: provider.customers.length + 1,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Container(
                        decoration: AppTheme.cardDecoration,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () {
                              context.read<POSProvider>().selectCustomer(null);
                              Navigator.pop(context);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: AppTheme.onSurfaceSubtle.withOpacity(0.1), shape: BoxShape.circle),
                                    child: const Icon(Icons.person_outline, color: AppTheme.onSurfaceSubtle),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(tr.t('walkInCustomer'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final customer = provider.customers[index - 1];
                    return Container(
                      decoration: AppTheme.cardDecoration,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () {
                            context.read<POSProvider>().selectCustomer(customer);
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                                  child: Text(customer.name[0], style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(customer.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
                                      Text(customer.phone ?? tr.t('noPhone'), style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12)),
                                    ],
                                  ),
                                ),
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProductItem(Product product, int index) {
    final out = product.quantity <= 0;
    final unit = product.unit ?? 'pcs';
    return Opacity(
      opacity: out ? 0.55 : 1,
      child: Container(
        decoration: AppTheme.cardDecoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: out
                ? null
                : () {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    final pos = context.read<POSProvider>();
                    final isPharmacy = auth.company?.types?.contains('pharmacy') ?? false;
                    final isPharmacyProduct = product.businessType == 'pharmacy' ||
                        product.genericName != null ||
                        product.dosage != null ||
                        product.form != null;
                    final ok = (isPharmacy && isPharmacyProduct)
                        ? pos.addToCartPharmacy(product)
                        : pos.addToCart(product);
                    if (!mounted) return;
                    if (ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${product.name} imeongezwa kwenye kikapu'),
                          backgroundColor: AppTheme.secondaryColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    } else if (pos.error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(pos.error!),
                          backgroundColor: AppTheme.errorColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundColor,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(Icons.inventory_2_rounded, size: 48, color: AppTheme.primaryColor),
                        ),
                        if (out)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.errorColor.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'HAKUNA STOO',
                                style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                      ],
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
                        maxLines: 2,
                        overflow: TextOverflow.visible,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(product.price),
                        style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Stoo: ${product.quantity == product.quantity.roundToDouble() ? product.quantity.toStringAsFixed(0) : product.quantity.toStringAsFixed(2)} $unit',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: out ? AppTheme.errorColor : AppTheme.onSurfaceSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).scale(delay: (index * 50).ms, curve: Curves.easeOutBack);
  }

  Widget _buildCheckoutBar() {
    final posProvider = context.watch<POSProvider>();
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.percent_rounded,
                  label: tr.t('discountPercent'),
                  onTap: _showDiscountDialog,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.payments_rounded,
                  label: posProvider.paymentMethod == 'cash' 
                    ? tr.t('cash') 
                    : posProvider.paymentMethod == 'credit' 
                      ? tr.t('credit') 
                      : tr.t('mobile'),
                  onTap: _showPaymentMethodPicker,
                  isActive: posProvider.paymentMethod != 'cash',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.t('total'), style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12, fontWeight: FontWeight.w500)),
                    Text(
                      CurrencyFormatter.format(posProvider.total),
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
                    onPressed: posProvider.cart.isEmpty || posProvider.isLoading 
                      ? null 
                      : () => _showPaymentDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: posProvider.isLoading 
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : Text(tr.t('completeSale')),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required VoidCallback onTap, bool isActive = false}) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppTheme.onSurface, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDiscountDialog() {
    final posProvider = context.read<POSProvider>();
    final controller = TextEditingController(text: posProvider.discountAmount.toString());
    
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Text('Weka Punguzo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
                    const SizedBox(height: 24),
                    Container(
                      decoration: AppTheme.cardDecoration,
                      child: TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          labelText: 'Kiasi cha Punguzo (Tsh)',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Text('Ghairi', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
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
                            child: ElevatedButton(
                              onPressed: () {
                                posProvider.setDiscount(double.tryParse(controller.text) ?? 0);
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text('WEKA PUNGUZO', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentMethodPicker() {
    final posProvider = context.read<POSProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Text('Njia ya Malipo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildPaymentMethodTile(
                      icon: Icons.money_rounded,
                      title: 'Pesa Taslimu',
                      subtitle: 'Malipo ya papo hapo',
                      value: 'cash',
                      groupValue: posProvider.paymentMethod,
                      onTap: () => posProvider.setPaymentMethod('cash'),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentMethodTile(
                      icon: Icons.credit_card_rounded,
                      title: 'Mkopo',
                      subtitle: 'Lazima uchague mteja',
                      value: 'credit',
                      groupValue: posProvider.paymentMethod,
                      onTap: () => posProvider.setPaymentMethod('credit'),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentMethodTile(
                      icon: Icons.phone_android_rounded,
                      title: 'Simu',
                      subtitle: 'M-Pesa, Tigo Pesa, n.k.',
                      value: 'mobile_money',
                      groupValue: posProvider.paymentMethod,
                      onTap: () => posProvider.setPaymentMethod('mobile_money'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required String groupValue,
    required VoidCallback onTap,
  }) {
    final isSelected = value == groupValue;
    return Container(
      decoration: isSelected 
        ? AppTheme.cardDecoration.copyWith(
            border: Border.all(color: AppTheme.primaryColor, width: 2),
          )
        : AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            onTap();
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : AppTheme.onSurfaceSubtle.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: isSelected ? AppTheme.primaryColor : AppTheme.onSurfaceSubtle),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? AppTheme.primaryColor : AppTheme.onSurface)),
                      Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle)),
                    ],
                  ),
                ),
                if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.primaryColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPaymentDialog() {
    final posProvider = context.read<POSProvider>();
    posProvider.setAmountPaid(posProvider.total);
    final amountController = TextEditingController(text: posProvider.total.toString());
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          decoration: const BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Text('Kamilisha Malipo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: AppTheme.cardDecoration.copyWith(color: AppTheme.primaryColor.withOpacity(0.05)),
                        child: Column(
                          children: [
                            _buildSummaryRow('Jumla ya Ankara', posProvider.total),
                            if (posProvider.discountAmount > 0) ...[
                              const SizedBox(height: 8),
                              _buildSummaryRow('Punguzo', posProvider.discountAmount, color: Colors.red),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        decoration: AppTheme.cardDecoration,
                        child: TextField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.secondaryColor),
                          decoration: const InputDecoration(
                            labelText: 'Kiasi Kilicholipwa (Tsh)',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          ),
                          onChanged: (value) {
                            final amount = double.tryParse(value) ?? 0;
                            posProvider.setAmountPaid(amount);
                            setDialogState(() {});
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (posProvider.changeAmount > 0)
                        _buildSummaryRow('Chenji', posProvider.changeAmount, color: Colors.green),
                      if (posProvider.amountDue > 0)
                        _buildSummaryRow('Denbi (Credit)', posProvider.amountDue, color: AppTheme.primaryColor),
                      const SizedBox(height: 32),
                      Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: posProvider.isLoading ? null : AppTheme.primaryGradient,
                          color: posProvider.isLoading ? AppTheme.onSurfaceSubtle.withOpacity(0.2) : null,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: posProvider.isLoading ? [] : [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: posProvider.isLoading ? null : () async {
                            final success = await posProvider.submitSale();
                            if (success && mounted) {
                              Navigator.pop(context);
                              context.read<InventoryProvider>().fetchProducts();
                              _showSuccessDialog();
                            } else if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(posProvider.error ?? 'Hitilafu imetokea'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          child: posProvider.isLoading 
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                            : const Text('THIBITISHA MALIPO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.1)),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(
          CurrencyFormatter.format(amount),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color ?? AppTheme.onSurface),
        ),
      ],
    );
  }

  void _showSuccessDialog() {
    final posProvider = context.read<POSProvider>();
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 64),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Hongera!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                ),
                const SizedBox(height: 12),
                Text(
                  'Mauzo yamekamilika kikamilifu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppTheme.onSurfaceSubtle),
                ),
                const SizedBox(height: 24),
                
                // Digital Receipt Section
                if (posProvider.lastTransaction != null) ...[
                  const Text('Skana Kupata Risiti (QR)', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                    ),
                    child: QrImageView(
                      data: '${AppConstants.apiBaseUrl.replaceAll('/api/v1', '')}/api/v1/receipts/${posProvider.lastTransaction['id']}',
                      version: QrVersions.auto,
                      size: 150.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: AppTheme.cardDecoration,
                          child: TextField(
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              hintText: 'Namba ya Simu (SMS)',
                              prefixIcon: const Icon(Icons.phone_android, color: AppTheme.primaryColor, size: 20),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              hintStyle: TextStyle(fontSize: 14, color: AppTheme.onSurfaceSubtle.withOpacity(0.5)),
                            ),
                            onSubmitted: (phone) async {
                              if (phone.isNotEmpty) {
                                try {
                                  await ReportService().sendReceipt(posProvider.lastTransaction['id'], phone);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Risiti imetumwa kikamilifu!'), backgroundColor: AppTheme.primaryColor));
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imeshindwa kutuma risiti'), backgroundColor: AppTheme.errorColor));
                                  }
                                }
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],

                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('SAWA', style: TextStyle(color: AppTheme.onSurfaceSubtle, fontWeight: FontWeight.bold)),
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
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            if (posProvider.lastTransaction != null) {
                              _showInvoicePreview(posProvider.lastTransaction);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('ANGALIA ANKARA', style: TextStyle(fontWeight: FontWeight.bold)),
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
    );
  }

  void _showInvoicePreview(dynamic txn) {
    final company = context.read<AuthProvider>().company;
    final List<String> documentTypes = ['INVOICE', 'DELIVERY NOTE', 'QUOTATION', 'ORDER', 'PAYMENT SLIP'];
    String selectedType = documentTypes.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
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
              const Text('Chagua Aina ya Hati', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: documentTypes.map((type) {
                    final isSelected = selectedType == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(type, style: TextStyle(
                          fontSize: 12, 
                          color: isSelected ? AppTheme.primaryColor : AppTheme.onSurfaceSubtle,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                        )),
                        onSelected: (_) {
                          setModalState(() {
                            selectedType = type;
                          });
                        },
                        backgroundColor: AppTheme.surfaceColor,
                        selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                        checkmarkColor: AppTheme.primaryColor,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: DocumentPreview(
                    title: selectedType,
                    documentNumber: txn['transaction_number'],
                    date: txn['created_at'].toString().split('T')[0],
                    company: {
                      'name': company?.name ?? 'DUKA-SALES',
                      'address': company?.address ?? 'Tanzania',
                      'logo': company?.logo,
                    },
                    client: {'name': txn['customer_name'] ?? 'Mteja wa Kawaida', 'phone': ''},
                    items: txn['items'],
                    subtotal: (txn['subtotal'] ?? 0).toDouble(),
                    tax: (txn['tax_amount'] ?? 0).toDouble(),
                    discount: (txn['discount_amount'] ?? 0).toDouble(),
                    total: (txn['total'] ?? 0).toDouble(),
                    type: selectedType,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('FUNGA', style: TextStyle(color: AppTheme.onSurfaceSubtle, fontWeight: FontWeight.bold)),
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
                        onPressed: () {},
                        icon: const Icon(Icons.print_rounded, size: 20),
                        label: const Text('CHAPISHA', style: TextStyle(fontWeight: FontWeight.bold)),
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
      ),
    );
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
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
                child: Text(
                  'Kikapu cha Mauzo',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                ),
              ),
              Expanded(
                child: Consumer<POSProvider>(
                  builder: (context, provider, _) {
                    if (provider.cart.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined, size: 64, color: AppTheme.onSurfaceSubtle.withOpacity(0.2)),
                            const SizedBox(height: 16),
                            Text('Kikapu kiko tupu', style: TextStyle(color: AppTheme.onSurfaceSubtle)),
                          ],
                        ),
                      );
                    }
                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: provider.cart.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = provider.cart[index];
                        final product = item['product'] as Product;
                        return Container(
                          decoration: AppTheme.cardDecoration,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Text(
                                        CurrencyFormatter.format(product.price),
                                        style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600, fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.backgroundColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline, color: AppTheme.primaryColor, size: 20),
                                        onPressed: () => provider.removeFromCart(index),
                                      ),
                                      Text(
                                        '${item['quantity']}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryColor, size: 20),
                                        onPressed: () {
                                          final ok = provider.addToCart(product);
                                          if (!context.mounted) return;
                                          if (!ok && provider.error != null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(provider.error!),
                                                backgroundColor: AppTheme.errorColor,
                                                behavior: SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              _buildCheckoutBar(),
            ],
          ),
        ),
      ),
    );
  }
}
