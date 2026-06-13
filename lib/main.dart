import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'controllers/transaction_controller.dart';
import 'localization/app_localizations.dart';
import 'views/main_shell.dart';
import 'views/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const VotreBudgetApp());
}

class VotreBudgetApp extends StatelessWidget {
  const VotreBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TransactionController()..charger(),
      child: Consumer<TransactionController>(
        builder: (context, controller, _) {
          return MaterialApp(
            title: 'Votre Budget',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: controller.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: controller.premierLancement
                ? const OnboardingScreen()
                : const MainShell(),
          );
        },
      ),
    );
  }
}