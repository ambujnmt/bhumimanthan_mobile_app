import 'package:bhumi_manthan/views/customer_app/models/search_suggestions_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

import '../property_search_screen_controller.dart';
import 'pss_common_widgets.dart';

const _listPadding = EdgeInsets.symmetric(
  horizontal: AppDimentions.defaultScreenPadding,
);

/// Grouped suggestions of the typed text.
class PssSuggestionsWidget extends StatelessWidget {
  PssSuggestionsWidget({super.key});

  final _con = Get.find<PropertySearchScreenController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final data = _con.suggestions.value;
      if (_con.searchFailed.value) {
        return ApiErrorWidget(height: 350, onRetry: _con.retrySearch);
      }
      if (_con.isSearching.value && data.isEmpty) return AppLoader.widget();

      return ListView(
        padding: _listPadding,
        children: [
          PssListTile(
            icon: Icons.search,
            title: 'Search for "${_con.query.value}"',
            subtitle: 'In project, title and location',
            onTap: () => _pick(() => _con.setKeyword(_con.query.value)),
          ),
          ..._group('Searches', [
            for (final s in data.searches)
              PssListTile(
                icon: Icons.auto_awesome_outlined,
                title: s.label,
                trailing: pssPropertiesCount(s.propertiesCount),
                onTap: () => _pick(() => _con.openSmartSearch(s)),
              ),
          ]),
          ..._group('Cities', data.cities.map(_placeTile).toList()),
          ..._group('Localities', data.localities.map(_placeTile).toList()),
          ..._group('Projects', [
            for (final p in data.projects)
              PssListTile(
                icon: Icons.apartment,
                title: p.name,
                subtitle: p.place,
                onTap: () => _pick(() => _con.openProject(p)),
              ),
          ]),
          ..._group('Builders', [
            for (final b in data.builders)
              PssListTile(
                icon: Icons.engineering_outlined,
                title: b.name,
                trailing: switch (b.projectsCount) {
                  null => null,
                  1 => '1 project',
                  final n => '$n projects',
                },
                onTap: () => _pick(() => _con.setKeyword(b.name)),
              ),
          ]),
          ..._group('More suggestions', data.more.map(_placeTile).toList()),
          heightSpace20,
        ],
      );
    });
  }

  void _pick(VoidCallback action) {
    closeKeyboard();
    action();
  }

  Widget _placeTile(SearchPlace place) => PssListTile(
    icon: place.isCity ? Icons.location_city : Icons.location_on_outlined,
    title: place.name,
    subtitle: place.isCity ? 'City' : place.city,
    trailing: pssPropertiesCount(place.propertiesCount),
    onTap: () => _pick(() => _con.selectPlace(place)),
  );

  List<Widget> _group(String title, List<Widget> tiles) => [
    if (tiles.isNotEmpty) ...[heightSpace15, PssTitle(title), ...tiles],
  ];
}

/// Results of the "Property ID" tab.
class PssLookupWidget extends StatelessWidget {
  PssLookupWidget({super.key});

  final _con = Get.find<PropertySearchScreenController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_con.query.value.length < 3) {
        return Padding(
          padding: const EdgeInsets.all(AppDimentions.screenPaddingXL),
          child: CustomText.kText(
            'Type at least 3 characters of the property ID',
            color: AppColors.subtitle,
            align: TextAlign.center,
          ),
        );
      }
      if (_con.searchFailed.value) {
        return ApiErrorWidget(height: 350, onRetry: _con.retrySearch);
      }
      final items = _con.lookupResults.toList();
      if (items.isEmpty) {
        return _con.isSearching.value
            ? AppLoader.widget()
            : NoDataAvailable(title: 'No property found', height: 350);
      }
      return ListView.separated(
        padding: _listPadding.copyWith(bottom: AppDimentions.screenPaddingXL),
        itemCount: items.length,
        separatorBuilder: (context, index) => heightSpace10,
        itemBuilder: (context, index) => _card(items[index]),
      );
    });
  }

  Widget _card(PropertyLookupModel item) {
    return GestureDetector(
      onTap: () => _con.openProperty(item),
      child: AppContainer(
        padding: EdgeInsets.zero,
        clip: Clip.hardEdge,
        borderColor: grey.shade300,
        child: Row(
          children: [
            AppNetworkImage(
              imgUrl: item.mainImage,
              height: 110,
              width: 110,
              fit: BoxFit.cover,
            ),
            widthSpace12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.kText(
                    '${item.propertyId} • ${item.listingType}',
                    size: 12,
                    lines: 1,
                    color: AppColors.subtitle,
                  ),
                  CustomText.kText(
                    item.title,
                    size: 14,
                    weight: FontWeight.w600,
                  ),
                  CustomText.kText(
                    item.place,
                    size: 12,
                    lines: 1,
                    color: grey.shade600,
                  ),
                  CustomText.kText(
                    formatShortPrice(item.price),
                    lines: 1,
                    color: AppColors.primary,
                    weight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            widthSpace8,
          ],
        ),
      ),
    );
  }
}
