import '../../../../../utils/app_imports.dart';

class CustomFloating extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final VoidCallback? onTap;
  const CustomFloating({super.key, this.text, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 45,
      child: FloatingActionButton.extended(
        // Several tabs show this button, so a shared hero tag would clash.
        heroTag: null,
        onPressed: onTap,
        backgroundColor: AppColors.primary,
        icon: Icon(icon ?? Icons.add, color: white),
        label: CustomText.kText(text ?? 'Add Property', color: white, size: 16),
      ),
    );
  }
}
