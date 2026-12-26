import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IA Réservation',
      theme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(255, 10, 13, 32),
        useMaterial3: true,
      ),
      home: const Scaffold(body: Center(child: Text('Firebase connecté ✅'))),
    );
  }
}
