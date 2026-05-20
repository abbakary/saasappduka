import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/supplier_provider.dart';
import '../../models/purchase.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';

class SupplierScreen extends StatefulWidget {
  const SupplierScreen({super.key});

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierProvider>().fetchSuppliers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Wauzaji (Suppliers)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 28),
            onPressed: () => _showSupplierDialog(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Container(
              decoration: AppTheme.cardDecoration,
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() {}),
                style: const TextStyle(color: AppTheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Tafuta muuzaji...',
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
            child: Consumer<SupplierProvider>(
              builder: (context, provider, _) {
                final suppliers = provider.searchSuppliers(_searchController.text);
                
                return RefreshIndicator(
                  onRefresh: () => provider.fetchSuppliers(),
                  color: AppTheme.primaryColor,
                  child: provider.isLoading && suppliers.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : suppliers.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: suppliers.length,
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final supplier = suppliers[index];
                            return _buildSupplierCard(supplier, index);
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

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.business_outlined, size: 80, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 24),
            const Text('Hakuna Wauzaji', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            const Text('Anza kwa kuongeza muuzaji mpya.', style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  Widget _buildSupplierCard(Supplier supplier, int index) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _showSupplierDialog(supplier: supplier),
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
                  child: const Icon(Icons.business_rounded, color: AppTheme.primaryColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 14, color: AppTheme.onSurfaceSubtle),
                          const SizedBox(width: 4),
                          Text(
                            supplier.phone ?? 'Hakuna namba',
                            style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Deni kwake', style: TextStyle(fontSize: 10, color: AppTheme.onSurfaceSubtle, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(supplier.currentDebt),
                      style: TextStyle(
                        color: supplier.currentDebt > 0 ? AppTheme.errorColor : AppTheme.secondaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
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

  void _showSupplierDialog({Supplier? supplier}) {
    final nameController = TextEditingController(text: supplier?.name);
    final contactPersonController = TextEditingController(text: supplier?.contactPerson);
    final phoneController = TextEditingController(text: supplier?.phone);
    final emailController = TextEditingController(text: supplier?.email);
    final addressController = TextEditingController(text: supplier?.address);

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
                supplier == null ? 'Ongeza Muuzaji' : 'Badili Muuzaji',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              _buildField('Jina la Kampuni/Muuzaji', nameController, Icons.business_outlined),
              const SizedBox(height: 16),
              _buildField('Mtu wa Mawasiliano', contactPersonController, Icons.person_outline_rounded),
              const SizedBox(height: 16),
              _buildField('Namba ya Simu', phoneController, Icons.phone_outlined, isNumber: true),
              const SizedBox(height: 16),
              _buildField('Baruapepe (Email)', emailController, Icons.email_outlined),
              const SizedBox(height: 16),
              _buildField('Anuani', addressController, Icons.location_on_outlined),
              const SizedBox(height: 32),
              Row(
                children: [
                  if (supplier != null)
                    Expanded(
                      flex: 1,
                      child: IconButton(
                        onPressed: () async {
                          // Add delete functionality if needed
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.errorColor.withOpacity(0.1),
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  if (supplier != null) const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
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
                        onPressed: () async {
                          final data = {
                            'name': nameController.text,
                            'contact_person': contactPersonController.text,
                            'phone': phoneController.text,
                            'email': emailController.text,
                            'address': addressController.text,
                          };

                          bool success;
                          if (supplier == null) {
                            success = await context.read<SupplierProvider>().addSupplier(data);
                          } else {
                            success = await context.read<SupplierProvider>().updateSupplier(supplier.id, data);
                          }

                          if (success && mounted) Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: Text(supplier == null ? 'ONGEZA MUUZAJI' : 'HIFADHI MABADILIKO'),
                      ),
                    ),
                  ),
                ],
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
            keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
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
}
