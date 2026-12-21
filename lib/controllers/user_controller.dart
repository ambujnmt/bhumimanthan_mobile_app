import 'package:bhumi_manthan/helpers/app_dialog.dart';
import 'package:bhumi_manthan/shared_prefs/storage/auth_prefs.dart';
import 'package:bhumi_manthan/shared_prefs/storage/user_storage.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

class UserController {
  static final user = Rxn<UserModel>();

  static final _api = ApiServices();

  static Future<void> init() async {
    user.value = UserStorage.getUserData();
    final token = UserStorage.getToken();
    debugPrint('token: $token');
    if (token == null || user.value == null) {
      if (AuthPrefs.isWithoutLogin()) {
        Get.offAllNamed(AppRoutes.mainScreen);
        return;
      }
      Get.offAllNamed(AppRoutes.loginScreen);
      return;
    }
    getUser();
    if (user.value?.role == 'customer') {
      Get.offAllNamed(AppRoutes.mainScreen);
      return;
    } else if (isSeller()) {
      Get.offAllNamed(SellerRoutes.sellerMainScreen);
      return;
    }
    AppToast.error('You can not login to the app.');
    AppLoader.show();
    await _clearUserData();
    AppLoader.close();
    Get.offAllNamed(AppRoutes.loginScreen);
  }

  static Future<bool> getUser() async {
    final res = await _api.get('/profile');
    if (res.code == 401) {
      Get.offAllNamed(AppRoutes.loginScreen);
      AppToast.error('Unauthorized');
      return false;
    }
    if (!res.success) return false;
    await UserStorage.setUserData(res.data['data']['user']);
    refreshUser();
    return true;
  }

  static void refreshUser() {
    user.value = UserStorage.getUserData();
  }

  static Future<void> logout() async {
    if (!await AppDialog.confirm(message: 'Are you sure to logout?')) {
      return;
    }
    AppLoader.show();
    await _clearUserData();
    AppLoader.close();
    Get.offAllNamed(AppRoutes.loginScreen);
  }

  static Future<void> _clearUserData() async {
    await waitForMilliSec(500);
    await SharedPrefs.clear();
    user.value = null;
  }

  static bool isSeller() {
    return ['super_admin', 'seller', 'broker'].contains(user.value?.role);
  }
}
