import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/customer_provider.dart';
import '../../models/customer.dart';
import '../../utils/theme.dart';
import '../../utils/currency_formatter.dart';

import '../../widgets/custom_bottom_nav.dart';
import '../dashboard/main_wrapper.dart';

class CustomerScreen extends StatefulWidget {
  final bool isInsideWrapper;
  const CustomerScreen({super.key, this.isInsideWrapper = false});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerProvider>().fetchCustomers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Wateja', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 28),
            onPressed: () => _showCustomerDialog(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: widget.isInsideWrapper ? null : CustomBottomNavBar(
        currentIndex: 3, // Mapping to Madeni (Debts/Customers)
        onTap: (index) {
          if (index != 3) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const MainWrapper()),
            );
          }
        },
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
                  hintText: 'Tafuta mteja...',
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
            child: Consumer<CustomerProvider>(
              builder: (context, provider, _) {
                final customers = provider.searchCustomers(_searchController.text);
                
                if (provider.isLoading && customers.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
                }

                if (customers.isEmpty) {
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
                          child: Icon(Icons.people_outline_rounded, size: 64, color: Colors.white.withOpacity(0.5)),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Hakuna wateja waliopatikana',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ).animate().fadeIn();
                }

                return RefreshIndicator(
                  onRefresh: provider.fetchCustomers,
                  backgroundColor: AppTheme.surfaceColor,
                  color: AppTheme.primaryColor,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: customers.length,
                    physics: const BouncingScrollPhysics(),
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return _buildCustomerCard(customer, index);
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

  Widget _buildCustomerCard(Customer customer, int index) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showCustomerDialog(customer: customer),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.person_rounded, color: AppTheme.primaryColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface, fontSize: 16),
                      ),
                      Text(
                        customer.phone ?? 'Hakuna namba',
                        style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Deni', style: TextStyle(fontSize: 10, color: AppTheme.onSurfaceSubtle, fontWeight: FontWeight.w500)),
                    Text(
                      CurrencyFormatter.format(customer.currentDebt),
                      style: TextStyle(
                        color: customer.currentDebt > 0 ? AppTheme.errorColor : AppTheme.secondaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceSubtle, size: 20),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, curve: Curves.easeOutQuad);
  }

  void _showCustomerDialog({Customer? customer}) {
    final nameController = TextEditingController(text: customer?.name);
    final phoneController = TextEditingController(text: customer?.phone);
    final emailController = TextEditingController(text: customer?.email);
    final addressController = TextEditingController(text: customer?.address);
    final taxIdController = TextEditingController(text: customer?.taxId);
    final vrnNoController = TextEditingController(text: customer?.vrnNo);
    final regionController = TextEditingController(text: customer?.region);
    final cityController = TextEditingController(text: customer?.city);
    final limitController = TextEditingController(text: customer?.creditLimit.toString());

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
                customer == null ? 'Ongeza Mteja' : 'Badili Mteja',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
              ),
              const SizedBox(height: 24),
              _buildField('Jina la Mteja', nameController, Icons.person_outline_rounded),
              const SizedBox(height: 16),
              _buildField('Namba ya Simu', phoneController, Icons.phone_outlined, isNumber: true),
              const SizedBox(height: 16),
              _buildField('Baruapepe (Email)', emailController, Icons.email_outlined),
              const SizedBox(height: 16),
              _buildField('Anwani (Physical Address)', addressController, Icons.location_on_outlined),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildField('TIN (Tax ID)', taxIdController, Icons.assignment_ind_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField('VRN No.', vrnNoController, Icons.assignment_outlined)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildField('Mkoa (Region)', regionController, Icons.map_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField('Wilaya/Mji (City)', cityController, Icons.location_city_outlined)),
                ],
              ),
              const SizedBox(height: 16),
              _buildField('Kikomo cha Mkopo (Tsh)', limitController, Icons.credit_card_rounded, isNumber: true),
              const SizedBox(height: 32),
              Row(
                children: [
                  if (customer != null) ...[
                    IconButton(
                      onPressed: () async {
                        // Implement delete if needed
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.errorColor.withOpacity(0.1),
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    if (customer.currentDebt > 0) ...[
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () async {
                          final provider = context.read<CustomerProvider>();
                          final success = await provider.sendDebtReminder(customer.id);
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(success ? 'Kikumbusho cha SMS kimetumwa!' : provider.error ?? 'Kosa limetokea'),
                              backgroundColor: success ? AppTheme.primaryColor : AppTheme.errorColor,
                            ));
                          }
                        },
                        icon: const Icon(Icons.sms_outlined, color: AppTheme.primaryColor),
                        tooltip: 'Tuma Kikumbusho cha SMS',
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ],
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Container(
                      height: 56,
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
                        onPressed: () async {
                          final data = {
                            'name': nameController.text,
                            'phone': phoneController.text,
                            'email': emailController.text,
                            'physical_address': addressController.text,
                            'tax_id': taxIdController.text,
                            'vrn_no': vrnNoController.text,
                            'region': regionController.text,
                            'city': cityController.text,
                            'credit_limit': double.tryParse(limitController.text) ?? 0.0,
                          };

                          bool success;
                          if (customer == null) {
                            success = await context.read<CustomerProvider>().addCustomer(data);
                          } else {
                            success = await context.read<CustomerProvider>().updateCustomer(customer.id, data);
                          }

                          if (success && mounted) Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: Text(
                          customer == null ? 'ONGEZA MTEJA' : 'HIFADHI MABADILIKO',
                          style: const TextStyle(fontWeight: FontWeight.bold),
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
}
