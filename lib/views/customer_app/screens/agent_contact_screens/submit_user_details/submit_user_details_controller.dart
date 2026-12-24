import 'dart:async';

import 'package:bhumi_manthan/controllers/auth_controller.dart';
import 'package:bhumi_manthan/views/customer_app/models/agent_number_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/property_details_screen_controller.dart';

import '../../broker_seller_details_screen/broker_seller_details_screen_controller.dart';
import '../agent_contact_details_screen.dart';

class SubmitUserDetailsController extends GetxController {
  static const resendWait = 45;

  final payload = Get.parameters as Map?;

  final user = UserController.user.value;

  final _api = ApiServices();

  final otp = Rxn<String>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final messageController = TextEditingController();

  final otpController = TextEditingController();

  final nameError = ''.obs;
  final emailError = ''.obs;
  final phoneError = ''.obs;
  final otpError = ''.obs;

  /// Seconds left before the OTP can be sent again.
  final secondsLeft = 0.obs;
  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    if (isClosed) return;
    secondsLeft(resendWait);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsLeft.value <= 1) timer.cancel();
      secondsLeft.value--;
    });
  }

  Future<void> onSubmit() async {
    if (!_validateForm()) return;
    closeKeyboard();
    AppLoader.show();
    otp.value = await AuthController.sendPhoneOtp(phoneController.text);
    AppLoader.close();
    if (otp.value != null) _startTimer();
  }

  Future<void> resendOtp() async {
    if (secondsLeft.value > 0) return;
    closeKeyboard();
    AppLoader.show();
    final newOtp = await AuthController.sendPhoneOtp(phoneController.text);
    await AppLoader.close();
    // Keep the OTP section open if resending fails.
    if (newOtp == null) return;
    otp.value = newOtp;
    otpController.clear();
    otpError('');
    _startTimer();
    AppToast.success('OTP resent successfully.');
  }

  Future<void> verifyOtp() async {
    if (otpController.text.isEmpty) {
      otpError('Please enter valid otp');
      return;
    }
    closeKeyboard();
    AppLoader.show();
    final otpToken = await AuthController.verifyPhoneOtp(
      phoneController.text,
      otpController.text,
    );
    await AppLoader.close();
    if (otpToken == null) return;
    _getAgentNumber(otpToken);
  }

  Future<void> _getAgentNumber(String otpToken) async {
    AppLoader.show();
    final res = await _api.post(
      '/leads',
      payload: {
        if (payload != null) ...payload ?? {},
        'user_id': user!.id,
        "name": nameController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "phone_verification_token": otpToken,
        "message": messageController.text,
      },
      showErrorToast: true,
      skipLocation: true,
    );
    await AppLoader.close();
    if (!res.success) return;
    final data = JsonParser.tryParse(
      res.data,
      (json) => AgentNumberModel.fromJson(json),
    );
    if (data == null || data.agent == null) {
      AppToast.error('Something went wrong, Please try again.');
      return;
    }
    final agent = data.agent;
    findController<PropertyDetailsScreenController>(
      tag: payload?['property_id']?.toString(),
    )?.agentNumber.value = agent!.phone;

    findController<BrokerSellerDetailsScreenController>()?.agentNumber.value =
        agent!.phone;

    Get.off(() => AgentContactDetailsScreen(data: data));
  }

  bool _validateForm() {
    bool isValid = true;

    // Name
    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Please enter your name';
      isValid = false;
    } else if (nameController.text.trim().length < 3) {
      nameError.value = 'Name must be at least 3 characters';
      isValid = false;
    } else {
      nameError.value = '';
    }

    // Email (Optional)
    final email = emailController.text.trim();

    if (!GetUtils.isEmail(email)) {
      emailError.value = 'Please enter a valid email address';
      isValid = false;
    } else {
      emailError.value = '';
    }

    // Phone
    final phone = phoneController.text.trim();

    if (!GetUtils.isPhoneNumber(phone)) {
      phoneError.value = 'Please enter valid 10-digit phone number';
      isValid = false;
    } else {
      phoneError.value = '';
    }

    return isValid;
  }

  @override
  void onInit() {
    super.onInit();
    nameController.text = user?.name ?? '';
    emailController.text = user?.email ?? '';
    phoneController.text = user?.phone ?? '';
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
