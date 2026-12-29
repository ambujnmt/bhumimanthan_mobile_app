import 'package:intl/intl.dart';

import '../../../../../utils/app_imports.dart';
import '../../../models/project_model.dart';
import '../../bottom_tab_screens/home_screen/widgets/distance_widget.dart';

/// One project of the full list. Details the API does not send are left out.
class ApsCardWidget extends StatelessWidget {
  final ProjectsModel item;

  const ApsCardWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final label = item.priceLabel?.trim() ?? '';
    final price = label.isNotEmpty
        ? label
        : formatProjectPrice(item.startingPrice);
    final address = [
      item.location,
      item.city,
      item.state,
    ].where((e) => e.trim().isNotEmpty).join(', ');

    return AppContainer(
      clip: Clip.antiAlias,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Get.toNamed(
          AppRoutes.projectDetailsScreen,
          arguments: {'id': item.id.toString()},
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AppNetworkImage(
                  imgUrl: item.image,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
                if (item.launchStatus.isNotEmpty)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: projectStatusColor(item.launchStatus),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: CustomText.kText(
                        item.launchStatus,
                        size: 11,
                        lines: 1,
                        color: white,
                        weight: FontWeight.w600,
                        family: CustomFonts.outfit,
                      ),
                    ),
                  ),
                if (item.distanceKm > 0)
                  Positioned(
                    bottom: 10,
                    left: 12,
                    child: distanceWidget(
                      NumberFormat(
                        '#,##,##0.#',
                        'en_IN',
                      ).format(item.distanceKm),
                    ),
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
                      Flexible(
                        child: CustomText.kText(
                          price,
                          size: 22,
                          lines: 1,
                          weight: FontWeight.w600,
                          color: AppColors.primary,
                          family: CustomFonts.outfit,
                        ),
                      ),
                      if (label.isEmpty && price != priceOnRequest) ...[
                        widthSpace5,
                        CustomText.kText(
                          'onwards',
                          size: 13,
                          lines: 1,
                          color: AppColors.subtitle,
                        ),
                      ],
                    ],
                  ),
                  CustomText.kText(
                    item.name,
                    lines: 1,
                    size: 16,
                    weight: FontWeight.w600,
                    family: CustomFonts.outfit,
                  ),
                  if (address.isNotEmpty) ...[
                    heightSpace6,
                    _iconRow(
                      Icons.location_on_outlined,
                      address,
                      color: AppColors.subtitle,
                    ),
                  ],
                  Divider(height: 20, thickness: 1.3, color: AppColors.hint),
                  if (item.configuration.isNotEmpty) ...[
                    _iconRow(Icons.king_bed_outlined, item.configuration),
                    heightSpace6,
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: item.builderName.isEmpty
                            ? const SizedBox.shrink()
                            : _iconRow(
                                Icons.apartment_rounded,
                                item.builderName,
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

  Widget _iconRow(IconData icon, String text, {Color color = black}) => Row(
    children: [
      Icon(icon, size: 17, color: AppColors.subtitle),
      const SizedBox(width: 5),
      Expanded(child: CustomText.kText(text, lines: 1, size: 13, color: color)),
    ],
  );
}
