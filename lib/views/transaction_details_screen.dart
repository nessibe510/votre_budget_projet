import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../localization/app_localizations.dart';
import '../services/format.dart';
import '../widgets/date_helper.dart';
import 'add_transaction_screen.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final String id;
  const TransactionDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TransactionController>();
    final loc = AppLocalizations.of(context);
    final t = c.parId(id);

    if (t == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(loc.t('no_expenses'))),
      );
    }

    final cat = t.categorie;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(loc.t('expense_details')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AddTransactionScreen(existant: t)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.expense),
            onPressed: () => _confirmDelete(context, c, loc),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Hero(
              tag: 'cat_${t.id}',
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [cat.color, cat.color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                        color: cat.color.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8)),
                  ],
                ),
                child: Icon(cat.icon, color: Colors.white, size: 40),
              ),
            ),
            const SizedBox(height: 16),
            Text(t.titre,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(formatAmount(t.montant),
                    style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary)),
                const SizedBox(width: 6),
                Text(c.devise,
                    style: const TextStyle(
                        fontSize: 16, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 6),
            Text(loc.categoryName(t.categorieKey),
                style: const TextStyle(
                    fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 6),
              decoration: AppStyles.card(),
              child: Column(
                children: [
                  _detailRow(Icons.calendar_today_outlined, loc.t('date'),
                      DateHelper.full(t.date,
                          loc.locale.languageCode)),
                  const Divider(height: 1),
                  _detailRow(Icons.category_outlined, loc.t('category'),
                      loc.categoryName(t.categorieKey),
                      dotColor: cat.color),
                  const Divider(height: 1),
                  _detailRow(Icons.notes_outlined, loc.t('note'),
                      t.note.isEmpty ? '—' : t.note),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          AddTransactionScreen(existant: t)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 2,
                  shadowColor: AppColors.primary.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(loc.t('edit_expense'),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value,
      {Color? dotColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textSecondary)),
          const Spacer(),
          if (dotColor != null) ...[
            Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: dotColor, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, TransactionController c,
      AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(loc.t('delete_expense_q')),
        content: Text(loc.t('delete_expense_msg')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(loc.t('cancel'))),
          TextButton(
            onPressed: () {
              c.supprimer(id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text(loc.t('delete'),
                style: const TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
  }
}
