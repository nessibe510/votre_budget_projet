import 'package:flutter/material.dart';

/// Palette de couleurs — basée sur le nouveau design (bleu).
class AppColors {
  // Bleu principal (nouveau design)
  static const Color primary = Color(0xFF2F8FFF);
  static const Color primaryDark = Color(0xFF1E7BF0);
  static const Color primaryLight = Color(0xFF5BA8FF);

  // Dégradé de la carte budget
  static const Color gradientStart = Color(0xFF5BA8FF);
  static const Color gradientEnd = Color(0xFF2F8FFF);

  // Couleurs des catégories
  static const Color alimentation = Color(0xFFF5A623); // orange/jaune
  static const Color transport = Color(0xFF2F8FFF); // bleu
  static const Color etudes = Color(0xFF8B7CF6); // violet
  static const Color loisirs = Color(0xFFFF5B7F); // rose/rouge
  static const Color sante = Color(0xFF10B981); // vert
  static const Color internet = Color(0xFF06B6D4); // cyan
  static const Color autres = Color(0xFF9CA3AF); // gris

  // Montants
  static const Color expense = Color(0xFFFF4D6A); // rouge
  static const Color income = Color(0xFF22C55E); // vert

  // Fond et surfaces
  static const Color background = Color(0xFFF4F8FE);
  static const Color surface = Colors.white;
  static const Color cardBg = Colors.white;

  // Texte
  static const Color textPrimary = Color(0xFF1A2332);
  static const Color textSecondary = Color(0xFF7B8794);
  static const Color textLight = Color(0xFFAEB6C1);

  // Divers
  static const Color divider = Color(0xFFEEF2F7);
  static const Color progressBg = Color(0xFFEEF2F7);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        background: AppColors.background,
      ),
      splashFactory: InkRipple.splashFactory,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SmoothTransitionBuilder(),
          TargetPlatform.iOS: _SmoothTransitionBuilder(),
          TargetPlatform.windows: _SmoothTransitionBuilder(),
          TargetPlatform.macOS: _SmoothTransitionBuilder(),
          TargetPlatform.linux: _SmoothTransitionBuilder(),
        },
      ),
    );
  }
}

/// Transition douce (fade + slide léger) pour plus de fluidité.
class _SmoothTransitionBuilder extends PageTransitionsBuilder {
  const _SmoothTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Styles de cartes réutilisables.
class AppStyles {
  static BoxDecoration card({double radius = 20}) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F8FFF).withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      );

  static LinearGradient get blueGradient => const LinearGradient(
        colors: [AppColors.gradientStart, AppColors.gradientEnd],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
