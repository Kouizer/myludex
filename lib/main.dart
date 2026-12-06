import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/constants/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Windows'ta SQLite'ın çalışabilmesi için FFI başlatıcısı
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(
    // Riverpod'u tüm uygulamaya dahil ediyoruz
    const ProviderScope(
      child: MyLudexApp(),
    ),
  );
}

class MyLudexApp extends StatelessWidget {
  const MyLudexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyLudex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
        ),
      ),
      // Şimdilik boş bir sayfa gösteriyoruz, bir sonraki adımda UI'ı bağlayacağız.
      home: const Scaffold(
        body: Center(
          child: Text('MyLudex Başlatılıyor...', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}