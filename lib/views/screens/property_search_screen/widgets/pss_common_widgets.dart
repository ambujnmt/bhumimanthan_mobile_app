import 'package:bhumi_manthan/utils/app_imports.dart';

class PssChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final IconData? leading;
  final IconData? trailing;
  final VoidCallback onTap;

  const PssChip({
    super.key,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? white : grey.shade800;
    return GestureDetector(
      onTap: onTap,
      child: AppContainer(
        color: isSelected ? AppColors.primary : white,
        borderColor: isSelected ? AppColors.primary : grey.shade300,
        borderRadius: AppDimentions.boxRadiusXXS,
        padding: EdgeInsets.all(AppDimentions.screenPaddingXS),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (leading != null) Icon(leading, size: 17, color: color),
            Flexible(
              child: CustomText.kText(
                label,
                size: 14,
                lines: 1,
                color: color,
                weight: FontWeight.w600,
              ),
            ),
            if (trailing != null) Icon(trailing, size: 15, color: color),
          ],
        ),
      ),
    );
  }
}

class PssTitle extends StatelessWidget {
  final String title;
  const PssTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return CustomText.kText(
      title,
      size: 14,
      lines: 1,
      weight: FontWeight.w600,
      family: CustomFonts.outfit,
      color: AppColors.subtitle,
    );
  }
}

class PssListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailing;
  final VoidCallback onTap;

  const PssListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: AppDimentions.screenPaddingS),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: grey.shade300)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: grey),
            widthSpace10,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.kText(title, size: 14, weight: FontWeight.w600),
                  if (subtitle?.isNotEmpty ?? false)
                    CustomText.kText(
                      subtitle!,
                      size: 12,
                      lines: 1,
                      color: grey.shade600,
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              widthSpace10,
              CustomText.kText(trailing!, size: 12, color: AppColors.subtitle),
            ],
          ],
        ),
      ),
    );
  }
}

String? pssPropertiesCount(int? count) =>
    count == null ? null : '$count ${count == 1 ? 'property' : 'properties'}';
