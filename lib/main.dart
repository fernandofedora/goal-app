import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/storage/prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final prefs = Prefs(await SharedPreferences.getInstance());
  runApp(
    ProviderScope(
      // Los errores muestran un botón "Reintentar"; sin reintentos ocultos.
      retry: (_, _) => null,
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const GoalsApp(),
    ),
  );
}
