import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../localization/app_localizations.dart';
import '../models/transaction.dart' as model;
import '../models/categorie.dart';
import '../services/format.dart';
import '../widgets/charts.dart';

class StatistiquesScreen extends StatelessWidget {
  const StatistiquesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TransactionController>();
    final loc = AppLocalizations.of(context);

    final entries = c.categoriesAvecDepenses;

    final segments = entries
        .map((e) => DonutSegment(
              e.value,
              Categories.byKey(e.key).color,
            ))
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= HEADER =================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.t('statistics'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // ================= DONUT =================
            Container(
              padding: const EdgeInsets.all(18),
              decoration: AppStyles.card(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.t('expenses_by_category'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (entries.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(loc.t('no_expenses')),
                      ),
                    )
                  else
                    Row(
                      children: [
                        SizedBox(
                          width: 130,
                          height: 130,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration:
                                const Duration(milliseconds: 900),
                            builder: (_, v, __) => CustomPaint(
                              painter: DonutChartPainter(
                                segments: segments,
                                progress: v,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),

                        Expanded(
                          child: Column(
                            children: entries.take(6).map((e) {
                              final pct = c
                                  .pourcentageCategorie(e.key)
                                  .round();

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: Categories.byKey(e.key).color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    Expanded(
                                      child: Text(
                                        loc.categoryName(e.key),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),

                                    Text(
                                      '$pct%',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ================= EVOLUTION =================
            Container(
              padding: const EdgeInsets.all(18),
              decoration: AppStyles.card(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loc.t('evolution')),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 140,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration:
                          const Duration(milliseconds: 1100),
                      builder: (_, v, __) => CustomPaint(
                        painter: LineChartPainter(
                          data: _evolution(c.transactions),
                          color: AppColors.primary,
                          progress: v,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ================= AVG =================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppStyles.blueGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.t('avg_per_day'),
                        style:
                            const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatAmount(c.moyenneParJour),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.trending_up,
                      color: Colors.white),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ================= TOTAL =================
            Container(
              padding: const EdgeInsets.all(18),
              decoration: AppStyles.card(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(loc.t('total_this_month')),
                      Text(
                        formatAmount(c.totalDepenses),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.wallet),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= EVOLUTION =================
  List<double> _evolution(List<model.Transaction> txs) {
    if (txs.isEmpty) return [0, 0];

    final sorted = [...txs]
      ..sort((a, b) => a.date.compareTo(b.date));

    final points = <double>[0];
    double cumul = 0;

    final step = (sorted.length / 8)
        .ceil()
        .clamp(1, sorted.length);

    for (int i = 0; i < sorted.length; i += step) {
      for (int j = i;
          j < i + step && j < sorted.length;
          j++) {
        cumul += sorted[j].montant;
      }
      points.add(cumul);
    }

    if (points.length < 2) points.add(cumul);

    return points;
  }
}