import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../localization/app_localizations.dart';
import '../models/transaction.dart' as model;
import '../models/categorie.dart';
import '../services/format.dart';
import '../widgets/date_helper.dart';
import 'transaction_details_screen.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  String _search = '';
  String? _filtreCategorie;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TransactionController>();
    final loc = AppLocalizations.of(context);

    // ================= LISTE FIREBASE =================
    List<model.Transaction> list = c.transactions;

    if (_search.isNotEmpty) {
      list = list
          .where((t) =>
              t.titre.toLowerCase().contains(_search.toLowerCase()))
          .toList();
    }

    if (_filtreCategorie != null) {
      list = list
          .where((t) => t.categorieKey == _filtreCategorie)
          .toList();
    }

    // ================= GROUP BY DATE =================
    final groups = <DateTime, List<model.Transaction>>{};

    for (final t in list) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      groups.putIfAbsent(d, () => []).add(t);
    }

    final sortedDates = groups.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.t('all_expenses'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    _iconBtn(Icons.search, () => _showSearch(loc)),
                    const SizedBox(width: 8),
                    _iconBtn(Icons.tune, () => _showFilter(loc)),
                  ],
                ),
              ],
            ),
          ),

          if (_filtreCategorie != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Chip(
                  label: Text(loc.categoryName(_filtreCategorie!)),
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  labelStyle: const TextStyle(color: AppColors.primary),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () =>
                      setState(() => _filtreCategorie = null),
                ),
              ),
            ),

          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Text(
                      loc.t('no_expenses'),
                      style: const TextStyle(
                        color: AppColors.textLight,
                      ),
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.fromLTRB(20, 8, 20, 110),
                    itemCount: sortedDates.length,
                    itemBuilder: (_, i) {
                      final date = sortedDates[i];
                      final items = groups[date]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              DateHelper.relativeLabel(date, context),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          ...items.map(
                            (t) => _row(context, t, c, loc),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ================= ROW =================
  Widget _row(
    BuildContext context,
    model.Transaction t,
    TransactionController c,
    AppLocalizations loc,
  ) {
    final cat = t.categorie;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              TransactionDetailsScreen(id: t.id),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: AppStyles.card(radius: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: cat.color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(cat.icon, color: cat.color, size: 22),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.titre,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc.categoryName(t.categorieKey),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  formatAmount(t.montant),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  c.devise,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ================= SEARCH =================
  void _showSearch(AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(loc.t('search')),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: loc.t('title'),
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _search = v),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _search = '');
              Navigator.pop(ctx);
            },
            child: Text(loc.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ================= FILTER =================
  void _showFilter(AppLocalizations loc) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  loc.t('filter'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              ...Categories.all.map(
                (cat) => ListTile(
                  leading: Icon(cat.icon, color: cat.color),
                  title: Text(loc.categoryName(cat.key)),
                  onTap: () {
                    setState(() => _filtreCategorie = cat.key);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}