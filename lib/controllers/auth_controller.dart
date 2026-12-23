import 'package:bhumi_manthan/helpers/app_dialog.dart';
import 'package:bhumi_manthan/shared_prefs/storage/user_storage.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/otp_input_screen/otp_input_screen_controller.dart';

import '../utils/app_imports.dart';

class AuthController {
  static final _api = ApiServices();

  static Future<bool> verifyOtp(String email, String otp) async {
    final res = await _api.post(
      '/verify-otp',
      payload: {"email": email, "otp": otp},
      showErrorToast: true,
    );
    return res.success;
  }

  static Future<bool> resendOtp(String email, {String? message}) async {
    AppLoader.show(message: message);
    final res = await _api.post(
      '/resend-otp',
      payload: {"email": email},
      showErrorToast: true,
    );
    AppLoader.close();
    return res.success;
  }

  /// Login type of a register role. Login calls a customer "buyer", register
  /// still uses "customer".
  static String loginType(String role) => role == 'customer' ? 'buyer' : role;

  /// [login] is an email or a phone number.
  /// [type] is the kind of account to log in to: buyer, seller or broker.
  static Future<void> login(
    String login,
    String password, {
    required String type,
  }) async {
    AppLoader.show();
    final res = await _api.post(
      '/login',
      payload: {"login": login, "password": password, "type": type},
    );

    if (res.code == 403) {
      await AppLoader.close();

      if (res.data['message'] ==
          'Please verify your email with OTP before login.') {
        // The OTP is sent to an email, so a phone number is not enough here.
        if (!GetUtils.isEmail(login)) {
          AppDialog.error(
            'Your email is not verified yet. Please login with your email '
            'address to verify it.',
            title: 'Verify Your Email',
          );
          return;
        }
        final success = await _verifyEmail(login);
        if (success) AuthController.login(login, password, type: type);
        return;
      }

      AppDialog.error(
        getErrorMessageFromRes(res.data),
        title: 'Account Access Restricted',
      );
      return;
    }

    await AppLoader.close();

    if (!res.success) {
      AppToast.error(getErrorMessageFromRes(res.data));
      return;
    }

    if (!res.success) return;
    AppLoader.show();
    await UserStorage.setToken(res.data['data']['token']);
    final success = await UserController.getUser();
    await AppLoader.close();
    if (success) {
      UserController.init();
      return;
    }
    UserStorage.clearUserToken();
    UserStorage.clearUserData();
  }

  static Future<bool> _verifyEmail(String email) async {
    final success = await resendOtp(email, message: 'Sending otp.');
    if (!success) return false;
    return await Get.toNamed(
          AppRoutes.otpInputScreen,
          arguments: OtpInputArguments(
            value: email,
            onResend: () => resendOtp(email),
            onVerify: (otp) async {
              AppLoader.show();
              final veficationSuccess = await verifyOtp(email, otp);
              await AppLoader.close();
              if (!veficationSuccess) return;
              Get.back(result: true);
            },
          ),
        ) ??
        false;
  }

  static Future<void> loginWithIdToken(String idToken) async {
    AppLoader.show();
    final res = await ApiServices().post(
      '/auth/firebase-login',
      payload: {'id_token': idToken, 'role': 'customer'},
      // showErrorToast: true,
    );
    if (res.code == 403) {
      AppLoader.close();
      AppDialog.error(
        getErrorMessageFromRes(res.data),
        title: 'Account Access Restricted',
      );
      return;
    }

    if (!res.success) {
      AppLoader.close();
      AppToast.error(getErrorMessageFromRes(res.data));
      return;
    }
    await UserStorage.setToken(res.data['data']['token']);
    final success = await UserController.getUser();
    await AppLoader.close();
    if (success) {
      UserController.init();
      return;
    }
    UserStorage.clearUserToken();
    UserStorage.clearUserData();
  }

  static Future<String?> sendPhoneOtp(String phone) async {
    final res = await _api.post(
      '/otp/phone/send',
      payload: {"phone": phone},
      showErrorToast: true,
    );
    if (!res.success) return null;
    return res.data['data']['debug_otp'];
  }

  static Future<String?> verifyPhoneOtp(String phone, String otp) async {
    final res = await _api.post(
      '/otp/phone/verify',
      payload: {'phone': phone, 'otp': otp},
      showErrorToast: true,
    );
    if (!res.success) return null;
    return res.data['data']['verification_token'];
  }

  static Future<bool> logoutFromServer() async {
    final res = await _api.post('/logout', showErrorToast: true);
    if (res.code == 401) return true;
    return res.success;
  }
}
