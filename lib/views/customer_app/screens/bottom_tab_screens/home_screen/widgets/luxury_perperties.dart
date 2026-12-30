import 'package:intl/intl.dart';

import '../../../../../../utils/app_imports.dart';
import '../../../../models/featured_property_model.dart';
import '../home_screen_controller.dart';
import 'distance_widget.dart';

class LuxuryPerperties extends StatelessWidget {
  LuxuryPerperties({super.key});
  final _con = Get.find<HomeScreenController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _con.luxuryItems.isEmpty
          ? SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 20),
              child: SectionWidget(
                title: 'Premium Luxury',
                onViewAll: () =>
                    Get.toNamed(AppRoutes.allLuxuryPropertiesScreen),
                content: SizedBox(
                  height: 330,
                  child: ListView.separated(
                    itemCount: _con.luxuryItems.length,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimentions.defaultScreenPadding,
                      vertical: 2,
                    ),
                    itemBuilder: (context, index) =>
                        LuxuryHomeCard(item: _con.luxuryItems[index]),
                    separatorBuilder: (context, index) => widthSpace15,
                  ),
                ),
              ),
            ),
    );
  }
}

/// One property of the luxury list. Details the API does not send are left
/// out.
class LuxuryHomeCard extends StatelessWidget {
  const LuxuryHomeCard({super.key, required this.item});
  final FeaturedProperty item;

  @override
  Widget build(BuildContext context) {
    final isRent = item.listingType.toLowerCase() == 'rent';
    final pricePerSqft = num.tryParse(item.pricePerSqft) ?? 0;
    final amenities = [
      if (item.amenities is List)
        for (final e in item.amenities as List)
          if (e != null && '$e'.trim().isNotEmpty) '$e'.trim(),
    ];
    final others = [
      item.furnishing,
      if (item.parking.trim().isNotEmpty) 'Parking: ${item.parking}',
    ].where((e) => e.trim().isNotEmpty).join(' • ');
    // The box has a fixed height, so a large system font takes some of the image.
    final largeFont = MediaQuery.textScalerOf(context).scale(10) > 10.5;

    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.propertyDetailsScreen,
        arguments: {'id': item.id},
      ),
      child: AppContainer(
        width: 340,
        clip: Clip.hardEdge,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppNetworkImage(
                      imgUrl: item.mainImage,
                      width: Get.width,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (item.listingType.isNotEmpty)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isRent
                              ? Colors.teal.shade700
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: CustomText.kText(
                          'For ${item.listingType}',
                          size: 11,
                          lines: 1,
                          weight: FontWeight.w700,
                          color: white,
                        ),
                      ),
                    ),
                  if (item.distanceKm > 0)
                    Positioned(
                      bottom: 10,
                      left: 10,
                      child: distanceWidget(
                        _number('#,##,##0.#', item.distanceKm),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: largeFont ? 7 : 6,
              child: Container(
                width: Get.width,
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimentions.screenPaddingXS,
                  horizontal: AppDimentions.screenPaddingS,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText.kText(
                      item.title,
                      size: 17,
                      lines: 1,
                      weight: FontWeight.w700,
                      family: CustomFonts.outfit,
                    ),
                    if (item.address.isNotEmpty)
                      _iconText(
                        Icons.location_on_outlined,
                        item.address,
                        color: AppColors.subtitle,
                      ),
                    Row(
                      spacing: 14,
                      children: [
                        if (item.bedrooms > 0)
                          _iconText(
                            Icons.bed_outlined,
                            '${item.bedrooms} ${item.bedrooms == 1 ? 'Bed' : 'Beds'}',
                          )
                        else if (item.propertyType.isNotEmpty)
                          Flexible(
                            child: _iconText(
                              Icons.home_work_outlined,
                              item.propertyType,
                            ),
                          ),
                        if (item.bathrooms > 0)
                          _iconText(
                            Icons.bathtub_outlined,
                            '${item.bathrooms} ${item.bathrooms == 1 ? 'Bath' : 'Baths'}',
                          ),
                        if (item.area > 0)
                          Flexible(
                            child: _iconText(
                              Icons.square_foot_rounded,
                              '${_number('#,##,##0', item.area)} sq.ft',
                            ),
                          ),
                      ],
                    ),
                    if (amenities.isNotEmpty)
                      Row(
                        spacing: 6,
                        children: [
                          for (final name in amenities.take(3))
                            // Longer names get more of the row; 4 covers the padding.
                            Flexible(flex: name.length + 4, child: _chip(name)),
                          if (amenities.length > 3)
                            _chip('+${amenities.length - 3}'),
                        ],
                      ),
                    Row(
                      children: [
                        CustomText.kText(
                          formatShortPrice(item.price),
                          size: 18,
                          lines: 1,
                          weight: FontWeight.w800,
                          color: AppColors.primary,
                          family: CustomFonts.outfit,
                        ),
                        widthSpace6,
                        if (isRent || pricePerSqft > 0)
                          Expanded(
                            child: CustomText.kText(
                              isRent
                                  ? '/month'
                                  : '${formatShortPrice(pricePerSqft)}/sq.ft',
                              size: 12,
                              lines: 1,
                              color: AppColors.subtitle,
                              align: isRent ? null : TextAlign.right,
                            ),
                          ),
                      ],
                    ),
                    if (item.status.isNotEmpty || others.isNotEmpty)
                      Text.rich(
                        TextSpan(
                          children: [
                            if (item.status.isNotEmpty)
                              TextSpan(
                                text: item.status,
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            if (item.status.isNotEmpty && others.isNotEmpty)
                              const TextSpan(text: ' • '),
                            TextSpan(text: others),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CustomText.kTextStyle(size: 11),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _number(String pattern, num value) =>
      NumberFormat(pattern, 'en_IN').format(value);

  Widget _iconText(IconData icon, String text, {Color color = black}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.subtitle),
      const SizedBox(width: 4),
      Flexible(child: CustomText.kText(text, size: 12, lines: 1, color: color)),
    ],
  );

  Widget _chip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: grey.shade100,
      borderRadius: BorderRadius.circular(6),
    ),
    child: CustomText.kText(text, size: 11, lines: 1),
  );
}
