import 'package:bhumi_manthan/controllers/auth_controller.dart';
import 'package:bhumi_manthan/services/google_auth_service.dart';
import 'package:bhumi_manthan/shared_prefs/storage/auth_prefs.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

class LoginScreenController extends GetxController {
  /// Account types to log in to: value sent to the API, and its label.
  static const types = {
    'buyer': 'Buyer',
    'seller': 'Seller',
    'broker': 'Broker',
  };

  /// True when the menu has already picked the account type. It can not be
  /// changed then, and the login without account option is hidden.
  final bool isTypeLocked = types.containsKey(Get.arguments);

  final RxString type = RxString(
    types.containsKey(Get.arguments) ? Get.arguments : 'buyer',
  );

  bool get isBuyer => type.value == 'buyer';

  String get typeLabel => types[type.value]!;

  /// Email or phone number.
  final loginController = TextEditingController();
  final passController = TextEditingController();

  final loginError = ''.obs;
  final passError = ''.obs;

  Future<void> onSubmit() async {
    if (!_validateForm()) return;
    closeKeyboard();
    AuthController.login(
      loginController.text.trim(),
      passController.text,
      type: type.value,
    );
  }

  bool _validateForm() {
    bool isValid = true;

    // Email or phone
    final login = loginController.text.trim();

    if (login.isEmpty) {
      loginError.value = 'Please enter your email or phone number';
      isValid = false;
    } else if (!GetUtils.isEmail(login) && !GetUtils.isPhoneNumber(login)) {
      loginError.value = 'Please enter a valid email or phone number';
      isValid = false;
    } else {
      loginError.value = '';
    }

    // Password
    final password = passController.text;

    if (password.isEmpty) {
      passError.value = 'Please enter your password';
      isValid = false;
    } else if (password.length < 8) {
      passError.value = 'Password must be at least 8 characters';
      isValid = false;
    } else {
      passError.value = '';
    }

    if (!isValid) return false;

    return true;
  }

  Future<void> signInWithGoogle() async {
    final idToken = await GoogleAuthService().signIn();
    debugPrint('id token:$idToken');
    if (idToken == null) {
      AppToast.error('Something went wrong.');
      return;
    }
    AuthController.loginWithIdToken(idToken);
  }

  @override
  void onInit() {
    super.onInit();
    // LocationController().getCityFromIp();
    AuthPrefs.markIntroAsDone();
  }
}
