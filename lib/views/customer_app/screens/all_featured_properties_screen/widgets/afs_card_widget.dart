import 'package:intl/intl.dart';

import '../../../models/featured_property_model.dart';
import '../../../../../utils/app_imports.dart';
import '../../bottom_tab_screens/home_screen/widgets/distance_widget.dart';

class FeaturedPropertyCard extends StatelessWidget {
  final String label;
  final FeaturedProperty property;

  /// Shows a "Remove" button on the image, for the favorites list.
  final VoidCallback? onRemove;

  const FeaturedPropertyCard({
    super.key,
    required this.label,
    required this.property,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isRent = property.listingType.toLowerCase() == 'rent';
    final pricePerSqft = num.tryParse(property.pricePerSqft) ?? 0;
    final area = property.area;
    final furnishing = [
      property.furnishing,
      // Already in the facts when there are no bedrooms.
      if (property.bedrooms > 0) property.propertyType,
    ].where((e) => e.trim().isNotEmpty).join(' • ');

    return AppContainer(
      clip: Clip.antiAlias,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Get.toNamed(
          AppRoutes.propertyDetailsScreen,
          arguments: {'id': property.id.toString()},
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AppNetworkImage(
                  imgUrl: property.mainImage,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),

                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (property.listingType.isNotEmpty)
                              _badge(
                                'For ${property.listingType}',
                                isRent
                                    ? Colors.teal.shade700
                                    : AppColors.primary,
                              ),
                            if ((property.badge ?? '').isNotEmpty)
                              _badge(
                                property.badge ?? '',
                                Colors.orange.shade700,
                              ),
                          ],
                        ),
                      ),
                      if (onRemove != null)
                        InkWell(
                          onTap: onRemove,
                          child: AppContainer(
                            borderRadius: AppDimentions.boxRadiusXS,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimentions.screenPaddingXS,
                              vertical: AppDimentions.screenPaddingXXS,
                            ),
                            child: CustomText.kText(
                              'Remove',
                              color: red,
                              size: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (property.distanceKm > 0)
                  Positioned(
                    bottom: 10,
                    left: 12,
                    child: distanceWidget(property.distanceKm.toString()),
                  ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CustomText.kText(
                        formatShortPrice(property.price),
                        size: 22,
                        lines: 1,
                        weight: FontWeight.w600,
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
                            size: 13,
                            lines: 1,
                            align: isRent ? null : TextAlign.right,
                            color: AppColors.subtitle,
                          ),
                        ),
                    ],
                  ),
                  CustomText.kText(
                    property.title,
                    lines: 1,
                    size: 16,
                    weight: FontWeight.w600,
                    family: CustomFonts.outfit,
                  ),
                  if (property.address.isNotEmpty) ...[
                    heightSpace6,
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 17,
                          color: AppColors.subtitle,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: CustomText.kText(
                            property.address,
                            lines: 1,
                            size: 13,
                            color: AppColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ],
                  Divider(height: 20, thickness: 1.3, color: AppColors.hint),
                  Row(
                    children: [
                      if (property.bedrooms > 0)
                        _detail(
                          Icons.king_bed_outlined,
                          '${property.bedrooms} ${property.bedrooms == 1 ? 'Bed' : 'Beds'}',
                        )
                      else if (property.propertyType.isNotEmpty)
                        _detail(
                          Icons.home_work_outlined,
                          property.propertyType,
                        ),
                      if (property.bathrooms > 0)
                        _detail(
                          Icons.bathtub_outlined,
                          '${property.bathrooms} ${property.bathrooms == 1 ? 'Bath' : 'Baths'}',
                        ),
                      if (area > 0)
                        _detail(
                          Icons.square_foot,
                          '${NumberFormat('#,##,##0', 'en_IN').format(area)} sq.ft',
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              if (property.status.isNotEmpty)
                                TextSpan(
                                  text: property.status,
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (property.status.isNotEmpty &&
                                  furnishing.isNotEmpty)
                                const TextSpan(text: ' • '),
                              TextSpan(text: furnishing),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CustomText.kTextStyle(size: 12),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 15,
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: CustomText.kText(
        text,
        size: 11,
        color: Colors.white,
        weight: FontWeight.w600,
        family: CustomFonts.outfit,
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 17, color: Colors.grey.shade700),
          const SizedBox(width: 5),
          Flexible(child: CustomText.kText(text, lines: 1, size: 12)),
        ],
      ),
    );
  }
}
