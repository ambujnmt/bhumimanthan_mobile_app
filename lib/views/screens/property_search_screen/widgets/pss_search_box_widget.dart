import 'package:bhumi_manthan/utils/app_imports.dart';

import '../property_search_screen_controller.dart';
import 'pss_common_widgets.dart';

/// Search box with the picked city, localities and keyword below it.
class PssSearchBoxWidget extends StatelessWidget {
  PssSearchBoxWidget({super.key});

  final _con = Get.find<PropertySearchScreenController>();

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      padding: EdgeInsets.zero,
      clip: Clip.hardEdge,
      borderColor: grey.shade300,
      margin: EdgeInsets.symmetric(
        horizontal: AppDimentions.defaultScreenPadding,
      ),
      child: Obx(
        () => Column(
          children: [
            SizedBox(height: 50, child: _textField()),
            if (!_con.isPropertyIdTab &&
                (_con.city.value != null || _con.keyword.value != null)) ...[
              Divider(height: 0, color: grey.shade300, thickness: 1.3),
              _selection(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _textField() {
    return TextField(
      controller: _con.textController,
      onChanged: _con.onTextChanged,
      onSubmitted: (_) => _con.submitText(),
      textInputAction: TextInputAction.search,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: _con.isPropertyIdTab
            ? 'Enter property ID, e.g. PROP-...'
            : 'City, locality, project or "3bhk noida"',
        hintStyle: CustomText.kTextStyle(color: grey, size: 14),
        border: InputBorder.none,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(15),
          child: Image.asset(Images.searchIcon, height: 20, width: 20),
        ),
        suffixIcon: _suffix(),
      ),
    );
  }

  Widget? _suffix() {
    if (_con.query.isNotEmpty) {
      return IconButton(
        tooltip: 'Clear',
        onPressed: _con.clearText,
        icon: Icon(Icons.close, color: AppColors.subtitle),
      );
    }
    if (_con.isPropertyIdTab) return null;
    if (_con.isLocating.value) {
      return SizedBox(width: 48, child: AppLoader.widget(size: 22));
    }
    return IconButton(
      tooltip: 'Search near me',
      onPressed: _con.useCurrentLocation,
      icon: Icon(Icons.my_location, color: AppColors.secondary),
    );
  }

  Widget _selection() {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.all(AppDimentions.screenPaddingXS),
        child: Row(
          spacing: 8,
          children: [
            if (_con.city.value != null)
              _chip(_con.city.value!, _con.removeCity),
            for (final name in _con.localities)
              _chip(name, () => _con.removeLocality(name)),
            if (_con.keyword.value != null)
              _chip('"${_con.keyword.value}"', () => _con.setKeyword(null)),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, VoidCallback onTap) => PssChip(
    label: label,
    isSelected: true,
    trailing: Icons.close,
    onTap: onTap,
  );
}
