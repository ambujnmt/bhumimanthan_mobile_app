import '../../../../../../utils/app_imports.dart';
import '../../../../../widgets/social_links.dart';
import '../menu_screen.dart';

class WithoutUser extends StatelessWidget {
  final ScrollController sc;
  const WithoutUser({super.key, required this.sc});

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: sc,
      padding: const EdgeInsets.all(16),
      children: [
        menuSectionTitle('ACCOUNT'),
        menuCard([
          MenuItem(
            icon: Icons.login_outlined,
            title: 'Login/Register',
            iconColor: Colors.red.shade600,
            titleColor: Colors.red.shade600,
            showArrow: false,
            onTap: () => Get.toNamed(AppRoutes.loginScreen),
          ),
        ]),
        const SizedBox(height: 24),
        menuSectionTitle('INFORMATION & SUPPORT'),
        menuCard([
          MenuItem(
            icon: Icons.description_outlined,
            title: 'Terms & Conditions',
            onTap: () => navigate(AppRoutes.termsAndConditions),
          ),
          MenuItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => navigate(AppRoutes.privacyPolicy),
          ),
          MenuItem(
            icon: Icons.support_agent_rounded,
            title: 'Contact Us',
            onTap: () => navigate(AppRoutes.contactUs),
          ),
          MenuItem(
            icon: Icons.quiz_outlined,
            title: 'FAQs',
            onTap: () => navigate(AppRoutes.faqs),
          ),
          MenuItem(
            icon: Icons.info_outline_rounded,
            title: 'About Us',
            onTap: () => navigate(AppRoutes.aboutUs),
          ),
        ]),

        const SocialLinks(),
        const SizedBox(height: 24),

        Center(
          child: CustomText.kText(
            'Bhumi Manthan',
            size: 13,
            color: Colors.grey.shade600,
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: CustomText.kText(
            'Version 1.0.0',
            size: 11,
            color: Colors.grey.shade500,
          ),
        ),
        heightSpace100,
      ],
    );
  }
}
