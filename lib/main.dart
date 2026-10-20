import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      // A interface oferece nova tentativa explícita para erros locais.
      retry: (retryCount, error) => null,
      child: const GestaoAcademicaApp(),
    ),
  );
}
