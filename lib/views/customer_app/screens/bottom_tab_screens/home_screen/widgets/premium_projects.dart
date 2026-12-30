import 'package:intl/intl.dart';

import '../../../../../../utils/app_imports.dart';
import '../../../../models/project_model.dart';
import '../home_screen_controller.dart';
import 'distance_widget.dart';

class PremiumProjects extends StatelessWidget {
  PremiumProjects({super.key});
  final _con = Get.find<HomeScreenController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _con.projects.isEmpty
          ? SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 20),
              child: SectionWidget(
                title: 'New Launch & Premium Projects',
                onViewAll: () => Get.toNamed(AppRoutes.allProjects),
                content: SizedBox(
                  height: 300,
                  child: ListView.separated(
                    itemCount: _con.projects.length,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimentions.defaultScreenPadding,
                      vertical: 2,
                    ),
                    itemBuilder: (context, index) =>
                        ProjectHomeCard(item: _con.projects[index]),
                    separatorBuilder: (context, index) => widthSpace15,
                  ),
                ),
              ),
            ),
    );
  }
}

/// One project of the home list. Details the API does not send are left out.
class ProjectHomeCard extends StatelessWidget {
  const ProjectHomeCard({super.key, required this.item});
  final ProjectsModel item;

  @override
  Widget build(BuildContext context) {
    final label = item.priceLabel?.trim() ?? '';
    final price = label.isNotEmpty
        ? label
        : formatProjectPrice(item.startingPrice);
    final address = [
      item.location,
      item.city,
    ].where((e) => e.trim().isNotEmpty).join(', ');

    // The box has a fixed height, so a large system font takes some of the image.
    final largeFont = MediaQuery.textScalerOf(context).scale(10) > 11.5;

    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.projectDetailsScreen,
        arguments: {'id': item.id},
      ),
      child: AppContainer(
        width: 250,
        clip: Clip.hardEdge,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Expanded(
              flex: largeFont ? 6 : 7,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppNetworkImage(
                      imgUrl: item.image,
                      width: Get.width,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (item.launchStatus.isNotEmpty)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: projectStatusColor(item.launchStatus),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: CustomText.kText(
                          item.launchStatus,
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
                      right: 10,
                      child: distanceWidget(
                        NumberFormat(
                          '#,##,##0.#',
                          'en_IN',
                        ).format(item.distanceKm),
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
                    if (item.builderName.isNotEmpty)
                      CustomText.kText(
                        item.builderName,
                        size: 12,
                        lines: 1,
                        weight: FontWeight.bold,
                        color: AppColors.subtitle,
                      ),
                    CustomText.kText(
                      item.name,
                      size: 17,
                      lines: 1,
                      weight: FontWeight.w700,
                      family: CustomFonts.outfit,
                    ),
                    if (address.isNotEmpty)
                      _iconRow(
                        Icons.location_on_outlined,
                        address,
                        AppColors.subtitle,
                      ),
                    if (item.configuration.isNotEmpty)
                      _iconRow(Icons.bed_outlined, item.configuration, black),
                    Row(
                      children: [
                        Flexible(
                          child: CustomText.kText(
                            price,
                            size: 16,
                            lines: 1,
                            weight: FontWeight.w700,
                            color: AppColors.primary,
                            family: CustomFonts.outfit,
                          ),
                        ),
                        if (label.isEmpty && price != priceOnRequest) ...[
                          widthSpace5,
                          CustomText.kText(
                            'onwards',
                            size: 11,
                            lines: 1,
                            color: AppColors.subtitle,
                          ),
                        ],
                      ],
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

  Widget _iconRow(IconData icon, String text, Color color) => Row(
    children: [
      Icon(icon, size: 15, color: AppColors.subtitle),
      const SizedBox(width: 4),
      Expanded(child: CustomText.kText(text, size: 12, lines: 1, color: color)),
    ],
  );
}
