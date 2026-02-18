import 'package:flutter/material.dart';
import 'package:flutter_riverpod/hooks_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class SplitFlowApp extends StatelessWidget {
  const SplitFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SplitFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
    );
  }
}
