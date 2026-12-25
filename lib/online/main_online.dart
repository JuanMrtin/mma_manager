/// La entrada del online, aparte de la del juego:
///   flutter run -t lib/online/main_online.dart
/// Con servidor, añadiendo --dart-define=SUPABASE_URL=... y
/// --dart-define=SUPABASE_ANON_KEY=...; sin eso, práctica contra la máquina.
library;

import 'package:flutter/material.dart';

import '../app_lang.dart';
import '../app_prefs.dart';
import '../theme/app_theme.dart';
import '../widgets/tx.dart';
import 'pantallas/inicio.dart';
import 'red.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPrefs.cargar();
  await cargarIdioma();
  final ServicioOnline servicio = ServicioSupabase.kUrl.isEmpty
      ? ServicioPractica()
      : ServicioSupabase(ServicioSupabase.kUrl, ServicioSupabase.kClave);
  runApp(AppOnline(servicio: servicio));
}

class AppOnline extends StatelessWidget {
  const AppOnline({super.key, required this.servicio});

  final ServicioOnline servicio;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BeStar MMA Online',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (context, child) => IdiomaScope(idioma: appLang, child: child!),
      home: InicioOnline(servicio: servicio),
    );
  }
}
