import 'package:get/get.dart';
import '../controller/user_controller.dart';
import '../controller/auth_controller.dart';
import '../controller/navigation_controller.dart';
import '../controller/quote_controller.dart';
import '../controller/quest_controller.dart';
import '../controller/grooming_controller.dart';
import '../controller/cardio_controller.dart';
import '../controller/stats_controller.dart';

/// App Bindings for GetX Dependency Injection
// Binding awal (Modul 8): menyuntikkan UserController secara permanen agar data user tersedia di semua halaman
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<UserController>(UserController(), permanent: true);
  }
}

// Binding untuk halaman Login & Register: pakai lazyPut+fenix agar AuthController dibuat saat butuh dan bisa dibuat ulang jika terhapus
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<UserController>()) {
      Get.put<UserController>(UserController(), permanent: true);
    }
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}

// Binding utama setelah login: mendaftarkan seluruh controller tab Home, Map, Stats, dan fitur detail
class MainBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<UserController>()) {
      Get.put<UserController>(UserController(), permanent: true);
    }
    if (!Get.isRegistered<AuthController>()) {
      Get.lazyPut<AuthController>(() => AuthController());
    }
    if (!Get.isRegistered<NavigationController>()) {
      Get.put<NavigationController>(NavigationController());
    }
    if (!Get.isRegistered<QuoteController>()) {
      Get.put<QuoteController>(QuoteController());
    }
    if (!Get.isRegistered<QuestController>()) {
      Get.put<QuestController>(QuestController());
    }
    if (!Get.isRegistered<GroomingController>()) {
      Get.lazyPut<GroomingController>(() => GroomingController());
    }
    if (!Get.isRegistered<CardioController>()) {
      Get.lazyPut<CardioController>(() => CardioController());
    }
    if (!Get.isRegistered<StatsController>()) {
      Get.put<StatsController>(StatsController());
    }
  }
}
