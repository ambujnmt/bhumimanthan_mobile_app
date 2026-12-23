import '../../../../../../utils/app_imports.dart';
import '../../../../../seller_broker_app/helpers/seller_listing.dart';
import '../menu_screen.dart';

/// Menu options that only a seller or broker gets: the tabs and the menu of
/// the seller app.
class SellerMenuOptions extends StatelessWidget {
  final UserModel user;

  const SellerMenuOptions({super.key, required this.user});

  /// The menu rebuilds with all the options once the role is assigned.
  Future<void> _checkAccess() async {
    AppLoader.show();
    final isLoaded = await UserController.getUser();
    await AppLoader.close();
    if (!isLoaded) {
      AppToast.error('Unable to check. Please try again.');
    } else if (UserController.user.value?.hasDashboardAccess != true) {
      AppToast.show('Role is not assigned yet.');
    }
  }

  void _openEnquiries(SellerListing type) {
    Get.toNamed(SellerRoutes.enquiriesScreen, arguments: type);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        menuSectionTitle('MY BUSINESS'),
        // Until the admin assigns a role, the seller options stay locked.
        if (!user.hasDashboardAccess)
          menuCard([
            MenuItem(
              icon: Icons.lock_clock_outlined,
              title: 'Dashboard not active yet',
              subtitle:
                  'Waiting for admin to assign a role. Tap to check again.',
              showArrow: false,
              onTap: _checkAccess,
            ),
          ])
        else ...[
          menuCard([
            MenuItem(
              icon: Icons.dashboard_outlined,
              title: 'Dashboard',
              onTap: () => navigate(AppRoutes.sellerDashboard),
            ),
            MenuItem(
              icon: Icons.home_work_outlined,
              title: 'My Properties',
              onTap: () => navigate(AppRoutes.sellerProperties),
            ),
            MenuItem(
              icon: Icons.apartment_outlined,
              title: 'My Projects',
              onTap: () => navigate(AppRoutes.sellerProjects),
            ),
            MenuItem(
              icon: Icons.event_outlined,
              title: 'My Events',
              onTap: () => navigate(AppRoutes.sellerEvents),
            ),
            MenuItem(
              icon: Icons.workspace_premium_outlined,
              title: 'Plans',
              onTap: () => navigate(SellerRoutes.plansScreen),
            ),
          ]),
          const SizedBox(height: 24),
          menuSectionTitle('ENQUIRIES'),
          menuCard([
            MenuItem(
              icon: Icons.home_work_outlined,
              title: 'Property Enquiries',
              subtitle: 'Leads received on your properties',
              onTap: () => _openEnquiries(SellerListing.property),
            ),
            MenuItem(
              icon: Icons.apartment_outlined,
              title: 'Project Enquiries',
              subtitle: 'Leads received on your projects',
              onTap: () => _openEnquiries(SellerListing.project),
            ),
            MenuItem(
              icon: Icons.event_outlined,
              title: 'Event Enquiries',
              subtitle: 'Registrations for your events',
              onTap: () => _openEnquiries(SellerListing.event),
            ),
          ]),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
