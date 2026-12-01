import 'package:get/get.dart';

/// Navigation Controller managing the 4-Tab Main Shell
/// Indexes:
/// 0 - HOME (HomePage)
/// 1 - MAP (CardioPage)
/// 2 - STATS (StatsPage)
/// 3 - PROFILE (ProfilePage)
// Mengatur perpindahan tab BottomNavigationBar tanpa stack (indexed navigation - Modul 4 & 8)
class NavigationController extends GetxController {
  static NavigationController get to => Get.find<NavigationController>();

  // Index tab aktif (0: Home, 1: Map/Cardio, 2: Stats, 3: Profile) yang diamati oleh Obx di MainShellPage
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    if (index >= 0 && index <= 3) {
      currentIndex.value = index;
    }
  }

  void switchToHome() => changeTab(0);
  void switchToMap() => changeTab(1);
  void switchToStats() => changeTab(2);
  void switchToProfile() => changeTab(3);
}
