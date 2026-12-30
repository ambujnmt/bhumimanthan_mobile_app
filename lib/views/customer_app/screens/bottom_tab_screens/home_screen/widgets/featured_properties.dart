import 'package:intl/intl.dart';
import 'package:bhumi_manthan/views/customer_app/models/featured_property_model.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/home_screen_controller.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/distance_widget.dart';

import '../../../../../../utils/app_imports.dart';

class FeaturedProperties extends StatelessWidget {
  FeaturedProperties({super.key});
  final _con = Get.find<HomeScreenController>();
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _con.featuredItems.isEmpty
          ? SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 20),
              child: SectionWidget(
                title: 'Featured Properties',
                onViewAll: () =>
                    Get.toNamed(AppRoutes.allFeaturedPropertiesScreen),
                content: SizedBox(
                  height: 160,
                  child: ListView.separated(
                    itemCount: _con.featuredItems.length,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimentions.defaultScreenPadding,
                      vertical: 2,
                    ),
                    itemBuilder: (context, index) =>
                        FeaturedHomeCard(item: _con.featuredItems[index]),
                    separatorBuilder: (context, index) => widthSpace15,
                  ),
                ),
              ),
            ),
    );
  }
}

/// One property of the featured list. Details the API does not send are left
/// out, such as the bedrooms of a shop.
class FeaturedHomeCard extends StatelessWidget {
  const FeaturedHomeCard({super.key, required this.item});
  final FeaturedProperty item;

  @override
  Widget build(BuildContext context) {
    final isRent = item.listingType.toLowerCase() == 'rent';
    final address = item.address;
    final pricePerSqft = num.tryParse(item.pricePerSqft) ?? 0;
    final area = item.area;

    // The box has a fixed height, so a large system font gets a one-line title.
    final largeFont = MediaQuery.textScalerOf(context).scale(10) > 11.5;

    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.propertyDetailsScreen,
        arguments: {'id': item.id},
      ),
      child: AppContainer(
        width: 330,
        clip: Clip.hardEdge,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Stack(
                children: [
                  AppNetworkImage(
                    imgUrl: item.mainImage,
                    height: Get.height,
                    width: Get.width,
                    fit: BoxFit.cover,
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
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: distanceWidget('${item.distanceKm}'),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 6,
              child: Padding(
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
                      size: 15,
                      lines: largeFont ? 1 : 2,
                      weight: FontWeight.w600,
                      family: CustomFonts.outfit,
                    ),
                    if (address.isNotEmpty)
                      Row(
                        children: [
                          Image.asset(Images.mapPinIcon, height: 14, width: 14),
                          widthSpace5,
                          Expanded(
                            child: CustomText.kText(
                              address,
                              size: 12,
                              lines: 1,
                              color: AppColors.subtitle,
                            ),
                          ),
                        ],
                      ),
                    Row(
                      children: [
                        CustomText.kText(
                          formatShortPrice(item.price),
                          size: 16,
                          lines: 1,
                          weight: FontWeight.w700,
                          color: AppColors.primary,
                          family: CustomFonts.outfit,
                        ),
                        widthSpace5,
                        if (isRent || pricePerSqft > 0)
                          Expanded(
                            child: CustomText.kText(
                              isRent
                                  ? '/month'
                                  : '${formatShortPrice(pricePerSqft)}/sq.ft',
                              size: 11,
                              lines: 1,
                              align: isRent ? null : TextAlign.right,
                              color: AppColors.subtitle,
                            ),
                          ),
                      ],
                    ),
                    Row(
                      spacing: 8,
                      children: [
                        if (item.bedrooms > 0)
                          _fact(Icons.bed_outlined, '${item.bedrooms}')
                        else if (item.propertyType.isNotEmpty)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 70),
                            child: CustomText.kText(
                              item.propertyType,
                              size: 12,
                              lines: 1,
                              weight: FontWeight.w600,
                            ),
                          ),
                        if (item.bathrooms > 0)
                          _fact(Icons.bathtub_outlined, '${item.bathrooms}'),
                        if (area > 0)
                          Flexible(
                            child: _fact(
                              Icons.square_foot_rounded,
                              '${NumberFormat('#,##,##0', 'en_IN').format(area)} sq.ft',
                            ),
                          ),
                      ],
                    ),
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
                          if (item.status.isNotEmpty &&
                              item.furnishing.isNotEmpty)
                            const TextSpan(text: ' • '),
                          TextSpan(text: item.furnishing),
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

  Widget _fact(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: grey.shade700),
      const SizedBox(width: 3),
      Flexible(
        child: CustomText.kText(
          text,
          size: 12,
          lines: 1,
          weight: FontWeight.w600,
        ),
      ),
    ],
  );
}
