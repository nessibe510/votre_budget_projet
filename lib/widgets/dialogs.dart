import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../localization/app_localizations.dart';
import '../services/format.dart';

void showEditBudgetDialog(BuildContext context) {
  final c = context.read<TransactionController>();
  final loc = AppLocalizations.of(context);
  final ctrl =
      TextEditingController(text: c.budgetTotal.toStringAsFixed(0));

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          const Icon(Icons.account_balance_wallet,
              color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(loc.t('modify_budget'))),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${loc.t('current_budget')} : ${formatAmount(c.budgetTotal)} ${c.devise}',
            style: const TextStyle(
                fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold),
            decoration: _decoration(loc.t('new_budget'), c.devise),
          ),
        ],
      ),
      actions: _actions(ctx, loc, () {
        final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
        if (v != null && v >= 0) {
          c.definirBudget(v);
          Navigator.pop(ctx);
        }
      }),
    ),
  );
}

void showEditNameDialog(BuildContext context) {
  final c = context.read<TransactionController>();
  final loc = AppLocalizations.of(context);
  final ctrl = TextEditingController(text: c.nom);

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          const Icon(Icons.person, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(loc.t('username'))),
        ],
      ),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: _decoration(loc.t('your_name'), null)
            .copyWith(hintText: loc.t('name_hint')),
      ),
      actions: _actions(ctx, loc, () {
        c.definirNom(ctrl.text);
        Navigator.pop(ctx);
      }),
    ),
  );
}

InputDecoration _decoration(String label, String? suffix) {
  return InputDecoration(
    labelText: label,
    suffixText: suffix,
    filled: true,
    fillColor: AppColors.background,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary),
    ),
  );
}

List<Widget> _actions(
    BuildContext ctx, AppLocalizations loc, VoidCallback onSave) {
  return [
    TextButton(
      onPressed: () => Navigator.pop(ctx),
      child: Text(loc.t('cancel'),
          style: const TextStyle(color: AppColors.textSecondary)),
    ),
    ElevatedButton(
      onPressed: onSave,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child:
          Text(loc.t('save'), style: const TextStyle(color: Colors.white)),
    ),
  ];
}
