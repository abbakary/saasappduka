import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/theme.dart';
import '../../utils/app_localizations.dart';
import 'company_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    final company = authProvider.company;
    final tr = context.tr;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: Text(tr.t('settings'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr.t('businessAccount'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CompanySettingsScreen()),
                    );
                  },
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Badili'),
                ),
              ],
            ).animate().fadeIn().slideY(begin: 0.1),
            const SizedBox(height: 16),
            _buildSettingsCard([
              _buildSettingsItem(
                icon: Icons.business_rounded,
                title: tr.t('businessName'),
                subtitle: company?.name ?? 'N/A',
                onTap: () {},
              ),
              _buildSettingsItem(
                icon: Icons.location_on_rounded,
                title: tr.t('location'),
                subtitle: company?.address ?? 'Dar es Salaam, Tanzania',
                onTap: () {},
              ),
              _buildSettingsItem(
                icon: Icons.phone_rounded,
                title: tr.t('phone'),
                subtitle: company?.phone ?? '+255 123 456 789',
                onTap: () {},
              ),
            ]),
            const SizedBox(height: 32),
            Text(
              tr.t('systemSettings'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
            ),
            const SizedBox(height: 16),
            _buildSettingsCard([
              _buildSettingsItem(
                icon: Icons.notifications_active_rounded,
                title: tr.t('notifications'),
                subtitle: tr.t('notificationsDesc'),
                onTap: () {},
                trailing: Switch(
                  value: true,
                  onChanged: (val) {},
                  activeThumbColor: AppTheme.primaryColor,
                ),
              ),
              _buildSettingsItem(
                icon: Icons.language_rounded,
                title: tr.t('language'),
                subtitle: languageProvider.isSwahili ? tr.t('swahili') : tr.t('english'),
                onTap: () async {
                  final selected = await showModalBottomSheet<String>(
                    context: context,
                    builder: (ctx) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            title: Text(tr.t('english')),
                            onTap: () => Navigator.of(ctx).pop('en'),
                          ),
                          ListTile(
                            title: Text(tr.t('swahili')),
                            onTap: () => Navigator.of(ctx).pop('sw'),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (selected != null) {
                    await context.read<LanguageProvider>().setLanguage(selected);
                  }
                },
              ),
              _buildSettingsItem(
                icon: Icons.security_rounded,
                title: tr.t('security'),
                subtitle: tr.t('changePassword'),
                onTap: () {},
              ),
            ]),
            const SizedBox(height: 32),
            _buildSettingsCard([
              _buildSettingsItem(
                icon: Icons.logout_rounded,
                title: tr.t('logout'),
                subtitle: tr.t('logoutDesc'),
                onTap: () => authProvider.logout(),
                titleColor: AppTheme.errorColor,
                iconColor: AppTheme.errorColor,
              ),
            ]),
            const SizedBox(height: 40),
            Center(
              child: Column(
                children: [
                  Text(
                    'DUKA-SALES v1.0.0',
                    style: TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '© 2026 Orbi Tech Solutions',
                    style: TextStyle(color: AppTheme.onSurfaceSubtle, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: children,
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
    Color? titleColor,
    Color? iconColor,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? AppTheme.primaryColor).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? AppTheme.primaryColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: titleColor ?? AppTheme.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 13, color: AppTheme.onSurfaceSubtle),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: AppTheme.onSurfaceSubtle),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
