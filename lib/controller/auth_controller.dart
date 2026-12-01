import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/user_model.dart';
import '../model/grooming_item_model.dart';
import '../service/hive_service.dart';
import '../service/session_service.dart';
import '../controller/user_controller.dart';
import '../routes/app_routes.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/game_config.dart';
import '../core/utils/date_helper.dart';

/// Authentication Controller managing Login, Register, Session, and Auto-login
// Controller autentikasi (Modul 3, 6, 8): memisahkan logika validasi, Hive user, dan session dari UI Login/Register
class AuthController extends GetxController {
  // Shorthand Get.find() agar bisa dipanggil dari mana saja lewat AuthController.to
  static AuthController get to => Get.find<AuthController>();

  // Text Editing Controllers
  // Mengambil teks input user dari TextField di LoginPage & RegisterPage (Modul 3)
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Reactive State
  // Variabel reaktif (.obs) GetX (Modul 8): saat nilainya berubah, UI di dalam Obx() otomatis ter-update
  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool consentAgreed = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onClose() {
    // Keep controllers intact to prevent disposal crashes during route transitions
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void toggleConsent(bool? value) {
    consentAgreed.value = value ?? false;
  }

  void clearInputs() {
    usernameController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    errorMessage.value = '';
    consentAgreed.value = false;
    isPasswordVisible.value = false;
    isConfirmPasswordVisible.value = false;
  }

  /// Handles Login Flow
  Future<bool> login() async {
    errorMessage.value = '';
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      errorMessage.value = 'ENTER CREDENTIALS TO ACCESS SYSTEM';
      _showErrorSnackbar(errorMessage.value);
      return false;
    }

    isLoading.value = true;
    try {
      // Cek kredensial langsung ke Hive Box 'users' menggunakan username sebagai key (Modul 6)
      final user = HiveService.usersBox.get(username);
      if (user == null || user.password != password) {
        errorMessage.value = 'ACCESS DENIED: INVALID CREDENTIALS';
        _showErrorSnackbar(errorMessage.value);
        return false;
      }

      // Valid session
      // Simpan status login di SharedPreferences agar auto-login berfungsi saat app dibuka ulang
      await SessionService.setIsLoggedIn(true);
      await SessionService.setActiveUsername(username);

      // Muat data UserModel ke UserController lalu pindah ke MainShellPage sambil menghapus stack Login (Modul 8)
      UserController.to.loadUser(username);
      clearInputs();
      Get.offAllNamed(AppRoutes.main);
      return true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles Register Flow with Mandatory Validation:
  /// 1. Unique non-empty username
  /// 2. Password >= 6 characters
  /// 3. Confirm password match
  /// 4. Consent checkbox agreed
  Future<bool> register() async {
    errorMessage.value = '';
    final username = usernameController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // 1. Username validation
    if (username.isEmpty) {
      errorMessage.value = 'IDENTIFIER CANNOT BE EMPTY';
      _showErrorSnackbar(errorMessage.value);
      return false;
    }

    if (HiveService.usersBox.containsKey(username)) {
      errorMessage.value = 'IDENTIFIER ALREADY REGISTERED IN SYSTEM';
      _showErrorSnackbar(errorMessage.value);
      return false;
    }

    // 2. Password length validation
    if (password.length < 6) {
      errorMessage.value = 'PASSWORD MUST BE AT LEAST 6 CHARACTERS';
      _showErrorSnackbar(errorMessage.value);
      return false;
    }

    // 3. Confirm password validation
    if (password != confirmPassword) {
      errorMessage.value = 'CIPHER CONFIRMATION DOES NOT MATCH';
      _showErrorSnackbar(errorMessage.value);
      return false;
    }

    // 4. Mandatory Consent Checkbox
    if (!consentAgreed.value) {
      errorMessage.value = 'SOVEREIGN PROTOCOL COVENANTS MUST BE ACCEPTED';
      _showErrorSnackbar(errorMessage.value);
      return false;
    }

    isLoading.value = true;
    try {
      final today = DateHelper.todayString();

      // Create new UserModel
      final newUser = UserModel(
        username: username,
        password: password,
        level: 1,
        exp: 0,
        hp: 100,
        strength: 0,
        endurance: 0,
        speed: 0,
        intelligence: 0,
        willpower: 0,
        appearance: 0,
        streakDays: 0,
        longestStreak: 0,
        lastActiveDate: today,
        createdAt: DateTime.now(),
        rankHistory: {'Novice': today},
        unlockedAchievements: {'the_awakening': today},
        growthSnapshots: {today: 0},
      );

      // Save user to Hive usersBox
      // Simpan objek user baru ke Hive dengan key = username (Modul 6)
      await HiveService.usersBox.put(username, newUser);

      // Seed 5 default grooming items
      // Isi 5 checklist grooming bawaan ke Hive untuk user yang baru mendaftar
      for (int i = 0; i < GameConfig.defaultGroomingItems.length; i++) {
        final title = GameConfig.defaultGroomingItems[i];
        final item = GroomingItemModel(
          id: '${username}_$i',
          username: username,
          title: title,
          isChecked: false,
          isDefault: true,
        );
        await HiveService.groomingItemsBox.add(item);
      }

      // Do not auto-login; ensure session is logged out so user enters login page
      await SessionService.setIsLoggedIn(false);
      await SessionService.setActiveUsername('');

      clearInputs();

      if (!Get.testMode) {
        Get.snackbar(
          'REGISTRATION SUCCESSFUL',
          'Operative identity registered. Enter credentials to log in.',
          backgroundColor: AppColors.surfaceElevated,
          colorText: AppColors.primary,
          borderColor: AppColors.primary,
          borderWidth: 1,
          borderRadius: 4,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(13),
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.check_circle_outline, color: AppColors.primary),
        );
      }

      Get.offAllNamed(AppRoutes.login);
      return true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles User Logout
  // Hapus sesi SharedPreferences, kosongkan state user, lalu reset route ke halaman Login
  Future<void> logout() async {
    await SessionService.clearSession();
    UserController.to.user.value = null;
    clearInputs();
    Get.offAllNamed(AppRoutes.login);
  }

  void _showErrorSnackbar(String message) {
    if (Get.testMode) return;
    Get.snackbar(
      'SYSTEM PROTOCOL ERROR',
      message,
      backgroundColor: AppColors.surfaceElevated,
      colorText: AppColors.primary,
      borderColor: AppColors.primary,
      borderWidth: 1,
      borderRadius: 4,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(13),
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.error_outline, color: AppColors.primary),
    );
  }
}
