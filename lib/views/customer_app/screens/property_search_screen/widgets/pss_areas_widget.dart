import 'dart:async';

import 'package:bhumi_manthan/views/customer_app/models/search_suggestions_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

import '../property_search_screen_controller.dart';
import 'pss_common_widgets.dart';

/// Popular cities, or the localities of the picked city.
class PssAreasWidget extends StatelessWidget {
  PssAreasWidget({super.key});

  final _con = Get.find<PropertySearchScreenController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimentions.defaultScreenPadding,
      ),
      child: Obx(() {
        if (_con.city.value == null) {
          return _section('Popular cities', [
            for (final name in _con.options.value!.cities.take(10))
              _chip(SearchPlace(name: name, isCity: true)),
          ]);
        }
        final areas = _con.areas
            .where((a) => !_con.localities.contains(a.name))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (areas.isNotEmpty) ...[
              _section(_con.areaTitle.value, areas.map(_chip).toList()),
              heightSpace10,
            ],
            PssChip(
              label: 'All localities in ${_con.city.value}',
              trailing: Icons.keyboard_arrow_down,
              onTap: () => Get.bottomSheet(
                const _CityLocalitiesSheet(),
                isScrollControlled: true,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _section(String title, List<Widget> chips) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      PssTitle(title),
      Wrap(spacing: 8, runSpacing: 10, children: chips),
    ],
  );

  Widget _chip(SearchPlace place) => PssChip(
    label: place.name,
    leading: Icons.add,
    onTap: () => _con.selectPlace(place),
  );
}

class _CityLocalitiesSheet extends StatefulWidget {
  const _CityLocalitiesSheet();

  @override
  State<_CityLocalitiesSheet> createState() => _CityLocalitiesSheetState();
}

class _CityLocalitiesSheetState extends State<_CityLocalitiesSheet> {
  final _con = Get.find<PropertySearchScreenController>();

  Timer? _debounce;
  int _request = 0;
  String _text = '';
  bool _isLoading = true;
  List<SearchPlace>? _items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    if (!_isLoading) setState(() => _isLoading = true);
    final items = await _con.getCityLocalities(_text);
    if (!mounted || request != _request) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  void _onChanged(String value) {
    _text = value.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height * .7,
      padding: const EdgeInsets.all(AppDimentions.defaultScreenPadding),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimentions.boxRadiusXL),
        ),
      ),
      child: Material(
        color: transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PssTitle('Localities in ${_con.city.value}'),
            TextField(
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Filter localities',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            Expanded(child: _list()),
          ],
        ),
      ),
    );
  }

  Widget _list() {
    if (_isLoading) return AppLoader.widget();
    final items = _items;
    if (items == null) return ApiErrorWidget(height: 300, onRetry: _load);
    if (items.isEmpty) {
      return NoDataAvailable(title: 'No localities found', height: 300);
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return PssListTile(
          icon: _con.localities.contains(item.name)
              ? Icons.check_circle
              : Icons.location_on_outlined,
          title: item.name,
          trailing: pssPropertiesCount(item.propertiesCount),
          onTap: () {
            Get.back();
            _con.selectPlace(item);
          },
        );
      },
    );
  }
}
