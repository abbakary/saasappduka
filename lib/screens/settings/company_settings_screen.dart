import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/company.dart';
import '../../models/bank_detail.dart';
import '../../utils/theme.dart';
import '../../utils/app_localizations.dart';

class CompanySettingsScreen extends StatefulWidget {
  const CompanySettingsScreen({super.key});

  @override
  State<CompanySettingsScreen> createState() => _CompanySettingsScreenState();
}

class _CompanySettingsScreenState extends State<CompanySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _signatoryController;
  
  List<BankDetail> _bankDetails = [];

  @override
  void initState() {
    super.initState();
    final company = context.read<AuthProvider>().company;
    _nameController = TextEditingController(text: company?.name);
    _addressController = TextEditingController(text: company?.address);
    _phoneController = TextEditingController(text: company?.phone);
    _emailController = TextEditingController(text: company?.email);
    _signatoryController = TextEditingController(text: company?.authorisedSignatory);
    _bankDetails = List.from(company?.bankDetails ?? []);
    if (_bankDetails.isEmpty) {
      _bankDetails.add(BankDetail(bankName: '', accountName: '', accountNumber: '', isPrimary: true));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _signatoryController.dispose();
    super.dispose();
  }

  void _addBank() {
    setState(() {
      _bankDetails.add(BankDetail(bankName: '', accountName: '', accountNumber: ''));
    });
  }

  void _removeBank(int index) {
    setState(() {
      _bankDetails.removeAt(index);
    });
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final data = {
      'name': _nameController.text,
      'address': _addressController.text,
      'phone': _phoneController.text,
      'email': _emailController.text,
      'authorised_signatory': _signatoryController.text,
      'bank_details': _bankDetails.map((b) => b.toJson()).toList(),
    };

    final success = await authProvider.updateCompany(data);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Mipangilio imehifadhiwa!' : 'Imeshindwa kuhifadhi mipangilio'),
          backgroundColor: success ? AppTheme.primaryColor : AppTheme.errorColor,
        ),
      );
      if (success) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Mipangilio ya Kampuni', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded, color: Colors.white),
            onPressed: _saveSettings,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Maelezo ya Kampuni'),
              const SizedBox(height: 16),
              _buildField('Jina la Biashara', _nameController, Icons.business_rounded),
              const SizedBox(height: 12),
              _buildField('Anwani', _addressController, Icons.location_on_rounded),
              const SizedBox(height: 12),
              _buildField('Simu', _phoneController, Icons.phone_rounded),
              const SizedBox(height: 12),
              _buildField('Email', _emailController, Icons.email_rounded),
              const SizedBox(height: 12),
              _buildField('Jina la Mwenye Mamlaka (Signatory)', _signatoryController, Icons.draw_rounded),
              
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle('Maelezo ya Benki'),
                  TextButton.icon(
                    onPressed: _addBank,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Ongeza Benki'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...List.generate(_bankDetails.length, (index) => _buildBankCard(index)),
              
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('HIFADHI MABADILIKO', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 13)),
        const SizedBox(height: 8),
        Container(
          decoration: AppTheme.cardDecoration,
          child: TextFormField(
            controller: controller,
            style: const TextStyle(color: AppTheme.onSurface),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBankCard(int index) {
    final bank = _bankDetails[index];
    final bankNameController = TextEditingController(text: bank.bankName);
    final accNameController = TextEditingController(text: bank.accountName);
    final accNumController = TextEditingController(text: bank.accountNumber);
    final branchController = TextEditingController(text: bank.branchName);
    final swiftController = TextEditingController(text: bank.swiftCode);
    final mmNameController = TextEditingController(text: bank.mobileMoneyName);
    final mmNumController = TextEditingController(text: bank.mobileMoneyNumber);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Benki #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              if (_bankDetails.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
                  onPressed: () => _removeBank(index),
                ),
            ],
          ),
          const Divider(),
          _buildBankField('Jina la Benki', bankNameController, (val) => _updateBank(index, bankName: val)),
          _buildBankField('Jina la Akaunti', accNameController, (val) => _updateBank(index, accountName: val)),
          _buildBankField('Namba ya Akaunti', accNumController, (val) => _updateBank(index, accountNumber: val)),
          _buildBankField('Tawi (Branch)', branchController, (val) => _updateBank(index, branchName: val)),
          _buildBankField('SWIFT Code', swiftController, (val) => _updateBank(index, swiftCode: val)),
          _buildBankField('Mobile Money (M-Pesa nk)', mmNameController, (val) => _updateBank(index, mobileMoneyName: val)),
          _buildBankField('Namba ya Mobile Money', mmNumController, (val) => _updateBank(index, mobileMoneyNumber: val)),
        ],
      ),
    );
  }

  Widget _buildBankField(String label, TextEditingController controller, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppTheme.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceSubtle),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _updateBank(int index, {String? bankName, String? accountName, String? accountNumber, String? branchName, String? swiftCode, String? mobileMoneyName, String? mobileMoneyNumber}) {
    final old = _bankDetails[index];
    _bankDetails[index] = BankDetail(
      id: old.id,
      bankName: bankName ?? old.bankName,
      accountName: accountName ?? old.accountName,
      accountNumber: accountNumber ?? old.accountNumber,
      branchName: branchName ?? old.branchName,
      swiftCode: swiftCode ?? old.swiftCode,
      mobileMoneyName: mobileMoneyName ?? old.mobileMoneyName,
      mobileMoneyNumber: mobileMoneyNumber ?? old.mobileMoneyNumber,
      isPrimary: old.isPrimary,
    );
  }
}
