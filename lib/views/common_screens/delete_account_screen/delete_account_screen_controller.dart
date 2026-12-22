import 'dart:async';

import 'package:bhumi_manthan/utils/app_imports.dart';

class DeleteAccountScreenController extends GetxController {
  static const resendWait = 45;

  final _api = ApiServices();

  final otpSent = false.obs;

  final otpController = TextEditingController();

  final otpError = ''.obs;

  /// Seconds left before the OTP can be sent again.
  final secondsLeft = 0.obs;
  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    secondsLeft(resendWait);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsLeft.value <= 1) timer.cancel();
      secondsLeft.value--;
    });
  }

  Future<void> sendOtp() async {
    if (secondsLeft.value > 0) return;
    AppLoader.show();
    final res = await _api.post(
      '/profile/delete/send-otp',
      showErrorToast: true,
    );
    AppLoader.close();
    if (!res.success) return;
    if (otpSent.value) AppToast.success('OTP resent successfully.');
    otpController.clear();
    otpError('');
    otpSent(true);
    _startTimer();
  }

  Future<void> deleteNow() async {
    if (otpController.text.length < 6) {
      otpError('Please enter valid otp');
      return;
    }
    UserController.deleteAccount(otpController.text);
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    super.onClose();
  }
}
