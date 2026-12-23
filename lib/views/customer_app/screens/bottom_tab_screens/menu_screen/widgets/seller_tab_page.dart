import '../../../../../../utils/app_imports.dart';

/// Opens a bottom tab of the seller app as a separate page from the customer
/// menu, with a back button that the tab itself does not have.
class SellerTabPage extends StatelessWidget {
  final Widget child;

  const SellerTabPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppbarBackScope(
      child: ColoredBox(
        color: AppColors.backgroundColor,
        child: SafeArea(top: false, child: child),
      ),
    );
  }
}
