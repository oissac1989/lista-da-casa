import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:lista_da_casa/presentation/home/home_screen.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';

/// Raiz visual do app: tema claro/escuro (segue o sistema) e pt-BR.
class ListaDaCasaApp extends StatelessWidget {
  const ListaDaCasaApp({super.key});

  static const title = 'Lista da Casa';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeScreen(),
    );
  }
}
