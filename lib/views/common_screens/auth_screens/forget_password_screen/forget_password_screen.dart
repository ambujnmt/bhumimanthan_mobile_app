import '../../../../utils/app_imports.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _api = ApiServices();

  final emailController = TextEditingController();
  final emailError = ''.obs;
  final apiError = ''.obs;

  final isLoading = false.obs;

  Future<void> _onSubmitted() async {
    apiError('');
    if (!GetUtils.isEmail(emailController.text)) {
      emailError('Please enter valid email address.');
      return;
    }
    closeKeyboard();
    isLoading(true);
    final res = await _api.post(
      '/forgot-password',
      payload: {"email": emailController.text},
    );
    isLoading(false);
    if (!res.success) {
      apiError(getErrorMessageFromRes(res.data));
      return;
    }
    Get.offNamed(
      AppRoutes.passwordResetSuccessScreen,
      arguments: {'email': emailController.text},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => IgnorePointer(
          ignoring: isLoading.value,
          child: ListView(
            padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
            children: [
              SizedBox(height: Get.mediaQuery.padding.top),
              Align(
                alignment: Alignment.centerLeft,
                child: Material(
                  color: grey.shade100,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: IconButton(
                    tooltip: 'Back',
                    onPressed: Get.back,
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
              heightSpace30,
              Center(child: _headerIcon()),
              heightSpace30,
              CustomText.kText(
                'Forgot Password?',
                size: 28,
                weight: FontWeight.w800,
                family: CustomFonts.outfit,
                align: TextAlign.center,
              ),
              heightSpace8,
              CustomText.kText(
                'No worries! Enter your registered email address and we will '
                'send you a link to reset your password.',
                size: 15,
                lines: null,
                align: TextAlign.center,
                color: AppColors.subtitle,
              ),
              heightSpace40,
              AppTextfield(
                label: 'Email address',
                hintText: 'Enter your email address',
                inputType: TextInputType.emailAddress,
                inputAction: TextInputAction.done,
                maxLines: 1,
                prefixIcon: Icon(
                  Icons.mail_outline_rounded,
                  color: AppColors.subtitle,
                ),
                controller: emailController,
                errorText: emailError,
                onChanged: (input) {
                  emailError('');
                  apiError('');
                },
              ),
              Obx(
                () => AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  child: apiError.value.isEmpty
                      ? const SizedBox(width: double.infinity)
                      : _errorBox(apiError.value),
                ),
              ),
              heightSpace25,
              CustomButton(
                showLoader: isLoading,
                text: 'Send Reset Link',
                onTap: () => _onSubmitted(),
              ),
              heightSpace30,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText.kText(
                    'Remember your password? ',
                    color: AppColors.subtitle,
                  ),
                  InkWell(
                    onTap: Get.back,
                    child: CustomText.kText(
                      'Login',
                      color: AppColors.primary,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              heightSpace40,
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerIcon() {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: .08),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        height: 82,
        width: 82,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: .15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.lock_reset_rounded,
          size: 44,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _errorBox(String message) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: red.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
        border: Border.all(color: red.withValues(alpha: .3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: red, size: 20),
          widthSpace8,
          Expanded(
            child: CustomText.kText(message, size: 14, lines: null, color: red),
          ),
        ],
      ),
    );
  }
}

class PasswordResetSuccessScreen extends StatelessWidget {
  const PasswordResetSuccessScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final e = (Get.arguments?['email'] as String?) ?? '';
    final email = e.isEmpty ? 'your email' : e;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 110,
                width: 110,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mark_email_read_rounded,
                  size: 58,
                  color: Colors.green.shade600,
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Password Reset Link Sent!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF15243B),
                ),
              ),

              const SizedBox(height: 16),

              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: Colors.blueGrey,
                  ),
                  children: [
                    const TextSpan(
                      text: 'We have sent a password reset link to\n',
                    ),
                    TextSpan(
                      text: email,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF15243B),
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              const Text(
                'Please check your inbox and follow the '
                'instructions to reset your password.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.blueGrey,
                ),
              ),

              const SizedBox(height: 40),

              CustomButton(text: 'Back to Login', onTap: Get.back),

              const SizedBox(height: 24),

              Text(
                'Didn’t receive the email? Check your spam folder.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
