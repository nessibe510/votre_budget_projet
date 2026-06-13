import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// MODEL — Catégorie d'une transaction.
class Categorie {
  /// Clé interne stable (ne change pas avec la langue).
  final String key;
  final IconData icon;
  final Color color;

  const Categorie({
    required this.key,
    required this.icon,
    required this.color,
  });
}

/// Liste centrale des catégories disponibles.
class Categories {
  static const List<Categorie> all = [
    Categorie(key: 'alimentation', icon: Icons.restaurant, color: AppColors.alimentation),
    Categorie(key: 'transport', icon: Icons.directions_car_filled, color: AppColors.transport),
    Categorie(key: 'etudes', icon: Icons.menu_book, color: AppColors.etudes),
    Categorie(key: 'loisirs', icon: Icons.music_note, color: AppColors.loisirs),
    Categorie(key: 'sante', icon: Icons.favorite, color: AppColors.sante),
    Categorie(key: 'internet', icon: Icons.wifi, color: AppColors.internet),
    Categorie(key: 'logement', icon: Icons.home_filled, color: Color(0xFF14B8A6)),
    Categorie(key: 'factures', icon: Icons.receipt_long, color: Color(0xFFF97316)),
    Categorie(key: 'vetements', icon: Icons.checkroom, color: Color(0xFFD946EF)),
    Categorie(key: 'cadeaux', icon: Icons.card_giftcard, color: Color(0xFFE11D48)),
    Categorie(key: 'voyage', icon: Icons.flight_takeoff, color: Color(0xFF0EA5E9)),
    Categorie(key: 'cafe', icon: Icons.local_cafe, color: Color(0xFFA16207)),
    Categorie(key: 'telephone', icon: Icons.phone_android, color: Color(0xFF6366F1)),
    Categorie(key: 'sport', icon: Icons.fitness_center, color: Color(0xFF22C55E)),
    Categorie(key: 'beaute', icon: Icons.spa, color: Color(0xFFEC4899)),
    Categorie(key: 'epargne', icon: Icons.savings, color: Color(0xFF10B981)),
    Categorie(key: 'autres', icon: Icons.category, color: AppColors.autres),
  ];

  static Categorie byKey(String key) {
    return all.firstWhere(
      (c) => c.key == key,
      orElse: () => all.last,
    );
  }
}
