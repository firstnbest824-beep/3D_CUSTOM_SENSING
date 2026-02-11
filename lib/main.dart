import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scanner_app/features/scan/data/repositories/hive_session_repository_impl.dart';
import 'package:scanner_app/features/scan/domain/entities/scan_session.dart';
import 'package:scanner_app/features/scan/presentation/providers/scan_controller.dart';
import 'package:scanner_app/features/scan/presentation/scan_screen.dart';

Future<void> main() async {
  await Hive.initFlutter();
  Hive.registerAdapter(ScanStatusAdapter());
  Hive.registerAdapter(UploadStatusAdapter());
  Hive.registerAdapter(ScanSessionImplAdapter());
  
  final sessionBox = await Hive.openBox<ScanSession>('sessions');

  runApp(ProviderScope(
    overrides: [
      sessionRepositoryProvider.overrideWithValue(HiveSessionRepositoryImpl(sessionBox)),
    ],
    child: const ScannerApp(),
  ));
}

class ScannerApp extends StatelessWidget {
  const ScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '3D Scanner',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ScanScreen(),
    );
  }
}
