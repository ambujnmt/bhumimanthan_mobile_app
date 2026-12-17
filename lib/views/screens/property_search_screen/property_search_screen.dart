import 'package:bhumi_manthan/utils/app_imports.dart';

import 'property_search_screen_controller.dart';
import 'widgets/pss_areas_widget.dart';
import 'widgets/pss_common_widgets.dart';
import 'widgets/pss_filters_widget.dart';
import 'widgets/pss_search_box_widget.dart';
import 'widgets/pss_suggestions_widget.dart';

class PropertySearchScreen extends StatefulWidget {
  const PropertySearchScreen({super.key});

  @override
  State<PropertySearchScreen> createState() => _PropertySearchScreenState();
}

class _PropertySearchScreenState extends State<PropertySearchScreen> {
  final _con = Get.put(PropertySearchScreenController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'Search Properties'),
      body: Obx(() {
        if (_con.isLoading.value) return AppLoader.widget();
        if (_con.options.value == null) {
          return ApiErrorWidget(onRetry: _con.loadOptions);
        }
        return Column(
          children: [
            _tabs(),
            PssSearchBoxWidget(),
            heightSpace10,
            Expanded(child: _content()),
          ],
        );
      }),
      bottomNavigationBar: Obx(
        () =>
            _con.options.value == null ||
                _con.isPropertyIdTab ||
                _con.query.isNotEmpty
            ? SizedBox.shrink()
            : _bottomBar(),
      ),
    );
  }

  Widget _tabs() {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
        child: Obx(
          () => Row(
            spacing: 8,
            children: [
              for (final tab in _con.options.value!.tabs)
                PssChip(
                  label: tab.label,
                  isSelected: _con.tabKey.value == tab.key,
                  onTap: () => _con.setTab(tab.key),
                ),
              PssChip(
                label: 'Property ID',
                isSelected: _con.isPropertyIdTab,
                onTap: () =>
                    _con.setTab(PropertySearchScreenController.propertyIdTab),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Obx(() {
      if (_con.isPropertyIdTab) return PssLookupWidget();
      if (_con.query.isNotEmpty) return PssSuggestionsWidget();
      return ListView(
        padding: EdgeInsets.only(bottom: AppDimentions.screenPaddingXL),
        children: [PssAreasWidget(), heightSpace15, PssFiltersWidget()],
      );
    });
  }

  Widget _bottomBar() {
    return CustomBottomNavContainer(
      child: Row(
        children: [
          if (_con.hasSelection) ...[
            Expanded(
              child: CustomButton(
                text: 'Clear All',
                color: transparent,
                border: Border.all(color: AppColors.secondary, width: 1.5),
                textColor: AppColors.secondary,
                onTap: _con.clearAll,
              ),
            ),
            widthSpace10,
          ],
          Expanded(
            child: CustomButton(
              text: switch (_con.count.value) {
                null => 'Show Properties',
                1 => '1 Property',
                final total => '$total Properties',
              },
              onTap: _con.openResults,
            ),
          ),
        ],
      ),
    );
  }
}
