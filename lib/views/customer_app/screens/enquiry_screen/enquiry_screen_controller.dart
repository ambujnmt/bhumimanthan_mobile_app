import 'dart:async';

import 'package:bhumi_manthan/controllers/auth_controller.dart';

import '../../../../utils/app_imports.dart';

class PropertyEnquiryScreenController extends GetxController {
  static const resendWait = 45;

  final user = UserController.user.value;

  final payload = Get.arguments as Map?;

  final otp = Rxn<String>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final otpController = TextEditingController();

  final consent = false.obs;

  final nameError = ''.obs;
  final phoneError = ''.obs;
  final emailError = ''.obs;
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

  Future<void> onSendOtp() async {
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
    if (otpController.text.length < 6) {
      otpError('Please enter valid otp.');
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
    AppLoader.show();

    final res = await ApiServices().post(
      '/leads',
      payload: {
        if (payload != null) ...payload ?? {},
        "name": nameController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "phone_verification_token": otpToken,
        // "message": "I am interested in this property. Please call me.",
        //     'subscribe': consent.value,
      },
      showErrorToast: true,
    );

    // final res = await ApiServices().post(
    //   '/enquiry',
    //   payload: {
    //     "property": property.slug,
    //     "name": nameController.text,
    //     "phone": phoneController.text,
    //     "email": emailController.text,
    //     'subscribe': consent.value,
    //     'phone_verification_token': otpToken,
    //   },
    //   showErrorToast: true,
    // );
    AppLoader.close();
    if (!res.success) return;
    Get.offNamed(AppRoutes.enquirySuccessScreen);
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

    // Phone
    final phone = phoneController.text.trim();

    if (!GetUtils.isPhoneNumber(phone)) {
      phoneError.value = 'Please enter valid 10-digit phone number';
      isValid = false;
    } else {
      phoneError.value = '';
    }

    // Email (optional, but validate if entered)
    final email = emailController.text.trim();

    if (!GetUtils.isEmail(email)) {
      emailError.value = 'Please enter a valid email address';
      isValid = false;
    } else {
      emailError.value = '';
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

class EnquirySuccessScreen extends StatelessWidget {
  const EnquirySuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),

                  // Success illustration
                  Container(
                    height: 116,
                    width: 116,
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        height: 82,
                        width: 82,
                        decoration: const BoxDecoration(
                          color: Color(0xFF269B68),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 52,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Enquiry Submitted!',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Thank you for your interest. Your enquiry has '
                    'been submitted successfully. Our team will '
                    'get in touch with you soon.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // What happens next
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: theme.colorScheme.primary.withValues(alpha: 0.05),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.support_agent_rounded,
                          size: 28,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'What happens next?',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Our property team will review your enquiry '
                                'and contact you with further details.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  CustomButton(
                    text: 'Go Back',
                    color: transparent,
                    textColor: black,
                    border: Border.all(color: AppColors.secondary, width: 1.2),
                    onTap: Get.back,
                  ),
                  heightSpace100,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
