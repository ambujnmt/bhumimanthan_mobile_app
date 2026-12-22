import '../../../../../utils/app_imports.dart';

/// Amenities of the property, as names from the API. Hidden when there are
/// none.
class PdsAmenities extends StatelessWidget {
  const PdsAmenities({super.key, required this.items});
  final List<String> items;

  static const _previewCount = 4;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox();
    return SectionWidget(
      title: 'Amenities',
      onViewAll: items.length > _previewCount
          ? () => Get.to(() => AllAmennitiesScreen(items: items))
          : null,
      padding: EdgeInsets.zero,
      content: amenitiesGrid(items, maxToShow: _previewCount),
    );
  }
}

class AllAmennitiesScreen extends StatefulWidget {
  const AllAmennitiesScreen({super.key, required this.items});
  final List<String> items;

  @override
  State<AllAmennitiesScreen> createState() => _AllAmennitiesScreenState();
}

class _AllAmennitiesScreenState extends State<AllAmennitiesScreen> {
  final sc = ScrollController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(scrollController: sc, title: 'Amenities'),
      body: ListView(
        controller: sc,
        padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
        children: [amenitiesGrid(widget.items)],
      ),
    );
  }
}

Widget amenitiesGrid(List<String> items, {int? maxToShow}) {
  return GridView.builder(
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: maxToShow != null
        ? items.length.clamp(0, maxToShow)
        : items.length,
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 180,
      mainAxisExtent: 72,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    ),
    itemBuilder: (context, index) {
      final name = items[index];
      return AppContainer(
        color: fromHex('f3f7fc'),
        borderRadius: 3,
        padding: EdgeInsets.all(AppDimentions.screenPaddingXS),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(amenityIcon(name), size: 24, color: Colors.blueGrey.shade700),
            const SizedBox(height: 6),
            Expanded(
              child: Center(
                child: CustomText.kText(
                  name,
                  lines: 2,
                  align: TextAlign.center,
                  size: 14,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Icon for an amenity name, found by a word in it. Checked in order, so the
/// more specific words come first.
IconData amenityIcon(String name) {
  final text = name.toLowerCase();
  for (final (words, icon) in _amenityIcons) {
    if (words.any(text.contains)) return icon;
  }
  return Icons.check_circle_outline;
}

const _amenityIcons = <(List<String>, IconData)>[
  (['pool', 'swim'], Icons.pool),
  (['gym', 'fitness'], Icons.fitness_center),
  (['power', 'backup', 'generator'], Icons.bolt),
  (['lift', 'elevator'], Icons.elevator),
  (['cctv', 'camera'], Icons.videocam),
  (['security', 'guard', 'gated'], Icons.security),
  (['parking'], Icons.local_parking),
  (['club'], Icons.apartment),
  (['garden', 'park', 'green', 'lawn'], Icons.grass),
  (['play', 'kid', 'child'], Icons.child_care),
  (['jog', 'track', 'walk'], Icons.directions_run),
  (['fire'], Icons.fire_extinguisher),
  (['rain', 'harvest'], Icons.water),
  (['water'], Icons.water_drop),
  (['wifi', 'wi-fi', 'internet'], Icons.wifi),
  (['air', ' ac', 'cool'], Icons.ac_unit),
  (['balcon'], Icons.balcony),
  (['terrace', 'roof'], Icons.roofing),
  (['solar'], Icons.solar_power),
  (['hall', 'community'], Icons.groups),
  (['game', 'sport', 'court'], Icons.sports_esports),
  (['restaurant', 'cafe', 'food', 'meal'], Icons.restaurant),
  (['pet'], Icons.pets),
  (['laundry', 'washing'], Icons.local_laundry_service),
  (['housekeep', 'clean'], Icons.cleaning_services),
  (['intercom'], Icons.phone_in_talk),
  (['shop', 'market', 'store'], Icons.storefront),
];
