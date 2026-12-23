import '../../../../utils/app_imports.dart';

class ContactUsSuccessScreen extends StatelessWidget {
  /// Email the user gave in the form.
  final String email;

  const ContactUsSuccessScreen({super.key, required this.email});

  static const _green = Color(0xFF269B68);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimentions.screenPaddingXL),
            child: Column(
              children: [
                _checkMark(),
                const SizedBox(height: 28),
                CustomText.kText(
                  'Message Sent!',
                  size: 26,
                  align: TextAlign.center,
                  weight: FontWeight.w700,
                  family: CustomFonts.outfit,
                ),
                const SizedBox(height: 10),
                CustomText.kText(
                  'Thank you for contacting Bhumi Manthan. '
                  'We have received your message.',
                  size: 15,
                  lines: null,
                  align: TextAlign.center,
                  color: AppColors.subtitle,
                ),
                const SizedBox(height: 28),
                _nextSteps(),
                const SizedBox(height: 28),
                CustomButton(text: 'Done', onTap: Get.back),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _checkMark() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _green.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            color: _green,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, size: 50, color: white),
        ),
      ),
    );
  }

  Widget _nextSteps() {
    return AppContainer(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      borderRadius: AppDimentions.boxRadiusXL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText.kText(
            'What happens next?',
            size: 16,
            weight: FontWeight.w700,
            family: CustomFonts.outfit,
          ),
          const SizedBox(height: 16),
          _step(
            Icons.mark_email_read_outlined,
            'Our team will review your message.',
          ),
          const SizedBox(height: 14),
          _step(
            Icons.support_agent_rounded,
            'We will contact you by phone or at $email.',
          ),
        ],
      ),
    );
  }

  Widget _step(IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 21, color: AppColors.secondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: CustomText.kText(
            text,
            size: 14,
            lines: null,
            color: AppColors.subtitle,
          ),
        ),
      ],
    );
  }
}
