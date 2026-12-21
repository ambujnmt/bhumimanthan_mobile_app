import 'package:bhumi_manthan/views/customer_app/models/search_options_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

import '../property_search_screen_controller.dart';
import 'pss_common_widgets.dart';

const _filterTitles = {
  'bedrooms': 'Bedrooms',
  'furnishing': 'Furnishing Status',
  'preferred_tenants': 'Preferred Tenants',
  'pg_sharing': 'PG Sharing',
  'pg_gender': 'PG For',
  'pg_meals': 'PG Meals',
};

class PssFiltersWidget extends StatelessWidget {
  PssFiltersWidget({super.key});

  final _con = Get.find<PropertySearchScreenController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filters = _con.options.value!.filters;
      return Column(
        spacing: 10,
        children: [
          _choices('Property Type', 'property_types', _con.propertyTypes),
          _section(
            'Budget',
            Row(
              spacing: 10,
              children: [
                _budget('Min ₹', 'No min', _con.minBudget, _con.setMinBudget),
                _budget('Max ₹', 'No max', _con.maxBudget, _con.setMaxBudget),
              ],
            ),
          ),
          for (final param in _con.visibleFilters)
            _choices(_filterTitles[param]!, param, filters[param]!),
          _choices('Listing Type', 'listing_type', filters['listing_type']!),
        ],
      );
    });
  }

  Widget _section(String title, Widget child) {
    return Container(
      width: double.infinity,
      color: white,
      padding: const EdgeInsets.all(AppDimentions.defaultScreenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [PssTitle(title), child],
      ),
    );
  }

  Widget _choices(String title, String param, List<SearchOption> choices) {
    if (choices.isEmpty) return SizedBox.shrink();
    final selected = _con.selected[param] ?? [];
    return _section(
      title,
      Wrap(
        spacing: 8,
        runSpacing: 10,
        children: [
          for (final c in choices)
            PssChip(
              label: c.label,
              isSelected: selected.contains(c.key),
              onTap: () => _con.toggleFilter(param, c.key),
            ),
        ],
      ),
    );
  }

  Widget _budget(
    String title,
    String hint,
    RxnInt value,
    void Function(int?) onChanged,
  ) {
    final current = value.value;
    final label = current == null
        ? hint
        : _con.budgets.firstWhereOrNull((b) => b.value == current)?.label ??
              formatPrice(current, decimalDigits: 0);

    // PopupMenuButton ignores null values, so "no limit" is -1.
    return Expanded(
      child: PopupMenuButton<int>(
        onSelected: (v) => onChanged(v < 0 ? null : v),
        itemBuilder: (context) => [
          PopupMenuItem(value: -1, height: 42, child: CustomText.kText(hint)),
          for (final b in _con.budgets)
            PopupMenuItem(
              value: b.value,
              height: 42,
              child: CustomText.kText(b.label),
            ),
        ],
        child: AppContainer(
          borderColor: grey.shade300,
          child: Row(
            children: [
              CustomText.kText(title, size: 14, weight: FontWeight.w700),
              widthSpace8,
              Expanded(
                child: CustomText.kText(
                  label,
                  size: 14,
                  lines: 1,
                  color: current == null ? grey : black,
                ),
              ),
              Icon(Icons.keyboard_arrow_down, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
