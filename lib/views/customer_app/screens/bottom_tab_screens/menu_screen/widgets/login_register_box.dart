import '../../../../../../utils/app_imports.dart';

/// Shown in the menu to a user who is not logged in: a separate login for each
/// account type, and one register option for all of them.
class LoginRegisterBox extends StatelessWidget {
  const LoginRegisterBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText.kText('Login / Register', size: 18, weight: .w700),
          heightSpace4,
          CustomText.kText(
            'Choose your account type to login',
            size: 12,
            color: grey.shade600,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _loginTile('buyer', 'Buyer', Icons.person_outline_rounded),
              widthSpace10,
              _loginTile('seller', 'Seller', Icons.storefront_outlined),
              widthSpace10,
              _loginTile('broker', 'Broker', Icons.handshake_outlined),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: grey.shade200),
          const SizedBox(height: 14),
          Center(
            child: CustomText.kText(
              'Don’t have an Account?',
              size: 12,
              color: grey.shade600,
            ),
          ),
          heightSpace10,
          CustomButton(
            text: 'Register',
            onTap: () => Get.toNamed(AppRoutes.registerScreen),
          ),
        ],
      ),
    );
  }

  Widget _loginTile(String type, String label, IconData icon) {
    final radius = BorderRadius.circular(12);
    return Expanded(
      child: Material(
        color: AppColors.primary.withValues(alpha: .06),
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => Get.toNamed(AppRoutes.loginScreen, arguments: type),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: .25),
              ),
            ),
            child: Column(
              children: [
                Icon(icon, size: 26, color: AppColors.primary),
                heightSpace8,
                CustomText.kText(label, size: 13, lines: 1, weight: .w700),
                CustomText.kText(
                  'Login',
                  size: 12,
                  weight: .w600,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
