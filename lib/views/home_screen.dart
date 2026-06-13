import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../localization/app_localizations.dart';
import '../models/transaction.dart' as model;
import '../models/categorie.dart';
import '../services/format.dart';
import '../widgets/charts.dart';
import '../widgets/date_helper.dart';
import '../widgets/dialogs.dart';
import 'transaction_details_screen.dart';
import 'historique_screen.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TransactionController>();
    final loc = AppLocalizations.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(c: c, loc: loc),
            const SizedBox(height: 20),
            _BudgetCard(c: c, loc: loc),
            const SizedBox(height: 16),
            // _TotalsCard(c: c, loc: loc),
            const SizedBox(height: 22),
            // _CategorySummary(c: c, loc: loc),
            const SizedBox(height: 22),
            _RecentExpenses(c: c, loc: loc),
          ],
        ),
      ),
    );
  }
}

// ================= HEADER =================
class _Header extends StatelessWidget {
  final TransactionController c;
  final AppLocalizations loc;

  const _Header({required this.c, required this.loc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => showEditNameDialog(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    children: [
                      TextSpan(text: '${loc.t('hello')}, '),
                      TextSpan(
                        text: c.nom,
                        style: const TextStyle(color: AppColors.primary),
                      ),
                      const TextSpan(text: ' 👋'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  loc.t('manage_easily'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ================= BUDGET CARD =================
class _BudgetCard extends StatelessWidget {
  final TransactionController c;
  final AppLocalizations loc;

  const _BudgetCard({required this.c, required this.loc});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showEditBudgetDialog(context),
      child: Container(
        width: double.infinity,
        height: 168,
        decoration: BoxDecoration(
          gradient: AppStyles.blueGradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    loc.t('budget_total'),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: c.basculerVisibiliteBudget,
                    icon: Icon(
                      c.budgetVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                c.budgetVisible
                    ? formatAmount(c.budgetTotal)
                    : '••••••',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                c.devise,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= RECENT =================
class _RecentExpenses extends StatelessWidget {
  final TransactionController c;
  final AppLocalizations loc;

  const _RecentExpenses({required this.c, required this.loc});

  @override
  Widget build(BuildContext context) {
    final recent = c.transactions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              loc.t('recent_expenses'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HistoriqueScreen(),
                  ),
                );
              },
              child: Text(loc.t('see_all')),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (recent.isEmpty)
          Text(loc.t('no_expenses'))
        else
          ...recent.map(
            (t) => _RecentRow(
              t: t,
              c: c,
              loc: loc,
            ),
          ),
      ],
    );
  }
}

// ================= RECENT ROW =================
class _RecentRow extends StatelessWidget {
  final model.Transaction t;
  final TransactionController c;
  final AppLocalizations loc;

  const _RecentRow({
    required this.t,
    required this.c,
    required this.loc,
  });

  @override
  Widget build(BuildContext context) {
    final cat = t.categorie;

    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TransactionDetailsScreen(id: t.id),
        ),
      ),
      leading: CircleAvatar(
        backgroundColor: cat.color.withOpacity(0.2),
        child: Icon(cat.icon, color: cat.color),
      ),
      title: Text(t.titre),
      subtitle: Text(loc.categoryName(t.categorieKey)),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            formatAmount(t.montant),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          Text(c.devise),
        ],
      ),
    );
  }
}