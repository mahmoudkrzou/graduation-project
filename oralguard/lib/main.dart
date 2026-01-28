import 'package:flutter/material.dart';
import 'package:oralguard/screens/notifications_screen.dart';
import 'package:oralguard/theme.dart';
import 'package:oralguard/screens/splash_screen.dart';
import 'package:oralguard/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'locale_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => LocaleProvider(), child: MyApp()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'Sentry Health - Oral Cancer Detection',
      debugShowCheckedModeBanner: false,
      locale: localeProvider.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: appTheme,
      home: SplashScreen(),
    );
  }
}