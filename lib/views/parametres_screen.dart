import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../localization/app_localizations.dart';
import '../services/format.dart';
import '../widgets/dialogs.dart';

class ParametresScreen extends StatelessWidget {
  const ParametresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TransactionController>();
    final loc = AppLocalizations.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.t('settings'),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 18),
            // Profil
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => showEditNameDialog(context),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: AppStyles.card(),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppStyles.blueGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.person,
                          color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.nom,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text(loc.t('tap_to_edit'),
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: AppColors.textLight),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            _sectionLabel(loc.t('general')),
            const SizedBox(height: 8),
            Container(
              decoration: AppStyles.card(),
              child: Column(
                children: [
                  _tile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: loc.t('budget_total'),
                    trailing:
                        '${formatAmount(c.budgetTotal)} ${c.devise}',
                    onTap: () => showEditBudgetDialog(context),
                  ),
                  _divider(),
                  _tile(
                    icon: Icons.attach_money,
                    title: loc.t('currency'),
                    trailing: c.devise,
                    onTap: () => _changeCurrency(context, c),
                  ),
                  _divider(),
                  _tile(
                    icon: Icons.language,
                    title: loc.t('language'),
                    trailing: _langName(c.locale.languageCode),
                    onTap: () => _changeLanguage(context, c, loc),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionLabel(loc.t('data')),
            const SizedBox(height: 8),
            Container(
              decoration: AppStyles.card(),
              child: Column(
                children: [
                  _tile(
                    icon: Icons.cloud_upload_outlined,
                    title: loc.t('backup'),
                    trailing: loc.t('backup_desc'),
                    onTap: () => _snack(context, loc.t('saved')),
                  ),
                  _divider(),
                  _tile(
                    icon: Icons.restore,
                    title: loc.t('restore'),
                    trailing: loc.t('restore_desc'),
                    onTap: () => _snack(context, loc.t('restored')),
                  ),
                  _divider(),
                  _tile(
                    icon: Icons.delete_outline,
                    title: loc.t('reset'),
                    trailing: loc.t('reset_desc'),
                    danger: true,
                    onTap: () => _confirmReset(context, c, loc),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionLabel(loc.t('about')),
            const SizedBox(height: 8),
            Container(
              decoration: AppStyles.card(),
              child: _tile(
                icon: Icons.info_outline,
                title: loc.t('about_app'),
                trailing: '',
                onTap: () => _showAbout(context, loc),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text('${loc.t('app_name')} v2.0.0',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textLight)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String t) => Text(t,
      style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary));

  Widget _divider() =>
      const Divider(height: 1, indent: 56, endIndent: 12);

  Widget _tile({
    required IconData icon,
    required String title,
    required String trailing,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon,
          color: danger ? AppColors.expense : AppColors.textSecondary,
          size: 22),
      title: Text(title,
          style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: danger ? AppColors.expense : AppColors.textPrimary)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(trailing,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textLight)),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right,
              color: AppColors.textLight, size: 20),
        ],
      ),
    );
  }

  String _langName(String code) {
    switch (code) {
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      default:
        return 'Français';
    }
  }

  void _changeLanguage(
      BuildContext context, TransactionController c, AppLocalizations loc) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(loc.t('language'),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            _langTile(ctx, c, 'fr', 'Français', '🇫🇷'),
            _langTile(ctx, c, 'ar', 'العربية', '🇲🇷'),
            _langTile(ctx, c, 'en', 'English', '🇬🇧'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _langTile(BuildContext ctx, TransactionController c, String code,
      String name, String flag) {
    final selected = c.locale.languageCode == code;
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(name),
      trailing: selected
          ? const Icon(Icons.check_circle, color: AppColors.primary)
          : null,
      onTap: () {
        c.definirLangue(Locale(code));
        Navigator.pop(ctx);
      },
    );
  }

  void _changeCurrency(BuildContext context, TransactionController c) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['MRU', 'MAD', 'EUR', 'USD', 'DZD', 'TND', 'SAR']
              .map((d) => ListTile(
                    title: Text(d),
                    trailing: c.devise == d
                        ? const Icon(Icons.check_circle,
                            color: AppColors.primary)
                        : null,
                    onTap: () {
                      c.definirDevise(d);
                      Navigator.pop(ctx);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context, TransactionController c,
      AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(loc.t('reset')),
        content: Text(loc.t('reset_confirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(loc.t('cancel'))),
          TextButton(
            onPressed: () {
              c.reinitialiser();
              Navigator.pop(ctx);
            },
            child: Text(loc.t('confirm'),
                style: const TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context, AppLocalizations loc) {
    showAboutDialog(
      context: context,
      applicationName: loc.t('app_name'),
      applicationVersion: '2.0.0',
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: AppStyles.blueGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.account_balance_wallet,
            color: Colors.white),
      ),
      children: [Text(loc.t('about_text'))],
    );
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating),
    );
  }
}
