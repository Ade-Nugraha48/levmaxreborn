import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';
import 'routes/app_bindings.dart';
import 'service/hive_service.dart';
import 'service/session_service.dart';
import 'service/notification_service.dart';

// Entry point aplikasi (Modul 1, 6, 7, 8): inisialisasi service lokal sebelum UI dijalankan
void main() async {
  // Memastikan binding Flutter siap sebelum memanggil plugin async (Hive, SharedPrefs, Notifikasi)
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Storage Layers (Modul 6)
  await HiveService.init();
  await SessionService.init();

  // Initialize Notification Service (Modul 7)
  await NotificationService.init();

  runApp(const LevMaxApp());
}

// Root widget aplikasi (Modul 2 & 8): memakai GetMaterialApp agar routing, DI, dan snackbar GetX aktif
class LevMaxApp extends StatelessWidget {
  const LevMaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Mengganti MaterialApp bawaan dengan GetMaterialApp untuk mengaktifkan route & controller GetX
    return GetMaterialApp(
      title: 'LEVMAX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      // Mendaftarkan UserController global permanen sejak aplikasi dibuka
      initialBinding: InitialBinding(),
      // Route awal diarahkan ke SplashPage untuk mengecek sesi auto-login
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
    );
  }
}
