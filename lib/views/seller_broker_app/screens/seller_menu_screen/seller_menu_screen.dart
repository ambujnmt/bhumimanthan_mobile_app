import 'package:bhumi_manthan/views/widgets/user_profile_card.dart';

import '../../../../utils/app_imports.dart';
import '../../../widgets/social_links.dart';
import '../../helpers/seller_listing.dart';

class SellerMenuScreen extends StatefulWidget {
  const SellerMenuScreen({super.key});

  @override
  State<SellerMenuScreen> createState() => _SellerMenuScreenState();
}

class _SellerMenuScreenState extends State<SellerMenuScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  // final _con = Get.put(SellerMenuScreenController());

  final sc = ScrollController();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: CustomAppbar(
        scrollController: sc,
        title: 'My Account',
        showLeading: false,
      ),
      body: ListView(
        controller: sc,
        padding: const EdgeInsets.all(16),
        children: [
          UserProfileCard(),
          const SizedBox(height: 24),
          menuSectionTitle('ACCOUNT'),
          menuCard([
            MenuItem(
              icon: Icons.person_outline_rounded,
              title: 'Edit Profile',
              subtitle: 'Manage your personal information',
              onTap: () => navigate(AppRoutes.editProfileScreen),
            ),

            MenuItem(
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              onTap: () => navigate(AppRoutes.notificationsScreen),
            ),
          ]),

          const SizedBox(height: 24),

          menuSectionTitle('ENQUIRIES'),
          menuCard([
            MenuItem(
              icon: Icons.home_work_outlined,
              title: 'Property Enquiries',
              subtitle: 'Leads received on your properties',
              onTap: () => openEnquiries(SellerListing.property),
            ),
            MenuItem(
              icon: Icons.apartment_outlined,
              title: 'Project Enquiries',
              subtitle: 'Leads received on your projects',
              onTap: () => openEnquiries(SellerListing.project),
            ),
            MenuItem(
              icon: Icons.event_outlined,
              title: 'Event Enquiries',
              subtitle: 'Registrations for your events',
              onTap: () => openEnquiries(SellerListing.event),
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

          const SizedBox(height: 24),
          menuSectionTitle('Account Actions'),
          menuCard([
            MenuItem(
              icon: Icons.delete_forever_outlined,
              title: 'Delete Account',
              iconColor: Colors.red.shade600,
              titleColor: Colors.red.shade600,
              showArrow: false,
              onTap: () => Get.toNamed(AppRoutes.deleteAccountScreen),
            ),
            MenuItem(
              icon: Icons.logout_rounded,
              title: 'Logout',
              iconColor: Colors.red.shade600,
              titleColor: Colors.red.shade600,
              showArrow: false,
              onTap: () => UserController.logoutWithConfirm(),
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
      ),
    );
  }
}

void navigate(String route) {
  Get.toNamed(route);
}

void openEnquiries(SellerListing type) {
  Get.toNamed(SellerRoutes.enquiriesScreen, arguments: type);
}

Widget menuSectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: CustomText.kText(
      title,
      size: 12,
      weight: FontWeight.w700,
      color: Colors.grey.shade600,
    ),
  );
}

Widget menuCard(List<MenuItem> items) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(
      children: List.generate(items.length, (index) {
        final item = items[index];

        return Column(
          children: [
            InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: (item.iconColor ?? Colors.blue.shade700)
                            .withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: item.iconColor ?? Colors.blue.shade700,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText.kText(
                            item.title,
                            size: 14,
                            weight: FontWeight.w600,
                            color: item.titleColor ?? Colors.black87,
                          ),
                          if (item.subtitle != null) ...[
                            const SizedBox(height: 4),
                            CustomText.kText(
                              item.subtitle!,
                              size: 11,
                              color: Colors.grey.shade600,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (item.showArrow)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey.shade500,
                        size: 22,
                      ),
                  ],
                ),
              ),
            ),
            if (index != items.length - 1)
              Divider(
                height: 1,
                thickness: 0.7,
                indent: 72,
                endIndent: 16,
                color: Colors.grey.shade200,
              ),
          ],
        );
      }),
    ),
  );
}

class MenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;
  final bool showArrow;

  const MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
    this.showArrow = true,
  });
}
