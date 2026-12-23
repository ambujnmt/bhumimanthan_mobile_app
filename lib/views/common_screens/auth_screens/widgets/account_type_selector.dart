import '../../../../utils/app_imports.dart';

/// Chips to pick one account type, on the login and register screens.
class AccountTypeSelector extends StatelessWidget {
  final String title;

  /// Value sent to the API, and its label.
  final Map<String, String> types;
  final RxString selected;

  const AccountTypeSelector({
    super.key,
    required this.title,
    required this.types,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText.kText(title, size: 14, weight: FontWeight.w600),
        heightSpace8,
        Obx(
          () => Row(
            children: [
              for (final MapEntry(key: value, value: label)
                  in types.entries) ...[
                if (value != types.keys.first) widthSpace8,
                Expanded(child: _chip(value, label)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(String value, String label) {
    final isSelected = selected.value == value;
    return ChoiceChip(
      label: SizedBox(
        width: double.infinity,
        child: Text(label, textAlign: TextAlign.center),
      ),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: AppColors.primary.withValues(alpha: .12),
      side: BorderSide(color: isSelected ? AppColors.primary : grey.shade300),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => selected(value),
    );
  }
}
