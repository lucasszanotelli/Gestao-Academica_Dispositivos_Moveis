import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/auth/data/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer(retry: (retryCount, error) => null);
  await container.read(authProvider.notifier).restaurar();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const GestaoAcademicaApp(),
    ),
  );
}
