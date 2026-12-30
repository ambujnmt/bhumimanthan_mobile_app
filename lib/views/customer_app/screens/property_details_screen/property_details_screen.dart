import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_about_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_amenities.dart';
// import 'package:bhumi_manthan/views/screens/property_details_screen/widgets/pds_bhk_and_type.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_floor_plan.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_video_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_location_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_property_details.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_seller_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/widgets/pds_similar_properties.dart';

import '../../../../utils/app_imports.dart';
import '../../../widgets/top_agents_slider.dart';
import 'property_details_screen_controller.dart';
import '../../models/propertiy_details_model.dart';
import 'widgets/pds_header_widget.dart';
import 'widgets/pds_image_widget.dart';

class PropertyDetailsScreen extends StatefulWidget {
  const PropertyDetailsScreen({super.key});

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  final sc = ScrollController();

  late final PropertyDetailsScreenController _con;

  @override
  void initState() {
    super.initState();
    _con = Get.put<PropertyDetailsScreenController>(
      PropertyDetailsScreenController(),
      tag: Get.arguments['id'].toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _con.data.value != null && _con.idOrSlug != null
            ? CustomAppbar1(
                scrollController: sc,
                title: _con.data.value!.title,
                actions: [
                  CustomCircleIconButton(
                    onTap: () => UserController.user.value == null
                        ? Get.toNamed(AppRoutes.loginScreen)
                        : _con.toggleFav(),
                    icon: Obx(
                      () => Image.asset(
                        _con.addedToFav.value
                            ? Images.bookmarkIconFilled
                            : Images.bookmarkIcon,
                        height: 22,
                        width: 22,
                        color: black,
                      ),
                    ),
                  ),
                  widthSpace12,
                ],
              )
            : CustomAppbar(title: ''),
        body: _con.idOrSlug == null
            ? ApiErrorWidget()
            : Obx(
                () => AppRefreshIndicator(
                  onRefresh: _con.refreshData,
                  child: _con.isLoading.value
                      ? AppLoader.widget()
                      : _con.data.value == null
                      ? ApiErrorWidget(onRetry: _con.refreshData)
                      : ListView(
                          controller: sc,
                          padding: EdgeInsets.zero,
                          children: [
                            PdsImageWidget(
                              images: _images(_con.data.value!),
                              onPlayVideo: _con.data.value!.hasVideo
                                  ? () => openPropertyVideo(_con.data.value!)
                                  : null,
                            ),
                            Transform.translate(
                              offset: const Offset(
                                0,
                                -AppDimentions.boxRadiusXL,
                              ),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                      AppDimentions.defaultScreenPadding,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundColor,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(
                                      AppDimentions.boxRadiusXL,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    PdsHeaderWidget(con: _con),
                                    heightSpace20,
                                    PdsAboutWidget(con: _con),
                                    heightSpace14,
                                    PdsPropertyDetails(con: _con),
                                    heightSpace10,
                                    PdsAmenities(
                                      items: _con.data.value!.amenities,
                                    ),
                                    if (_con
                                        .data
                                        .value!
                                        .floorPlanImage
                                        .isNotEmpty) ...[
                                      heightSpace10,
                                      PdsFloorPlan(con: _con),
                                    ],
                                    heightSpace10,
                                    PdsLocationWidget(con: _con),
                                    if (_con.data.value!.locationImage
                                            ?.trim()
                                            .isNotEmpty ??
                                        false) ...[
                                      heightSpace10,
                                      _locationImage(
                                        _con.data.value!.locationImage!,
                                      ),
                                    ],
                                    // AppContainer(
                                    //   height: 200,
                                    //   child: AppNetworkImage(
                                    //     imgUrl:
                                    //         'https://maps.googleapis.com/maps/api/staticmap?center=${_con.data.value!.latitude},${_con.data.value!.longitude}&zoom=15&key=',
                                    //     fit: BoxFit.cover,
                                    //   ),
                                    // ),
                                    heightSpace17,
                                    PdsSellerWidget(con: _con),
                                  ],
                                ),
                              ),
                            ),
                            // BrokerSellerSlider(items: _brokerSellerList),
                            // heightSpace17,
                            PdsSimilarProperties(con: _con),
                            // Read here so that the list shows once it has loaded.
                            if (_con.agents.isNotEmpty) ...[
                              heightSpace20,
                              TopAgentsSlider(agents: _con.agents.toList()),
                            ],
                            heightSpace100,
                          ],
                        ),
                ),
              ),
      ),
    );
    // return Material(
    //   color: white,
    //   child: Obx(
    //     () => AppFadeAnimatedSwitcher(
    //       durationMs: 250,
    //       child: _con.isLoading.value
    //           ? Scaffold(
    //               key: UniqueKey(),
    //               appBar: CustomAppbar(title: 'Details'),
    //               body: AppLoader.widget(),
    //             )
    //           : _con.idOrSlug == null || _con.data.value == null
    //           ? Scaffold(
    //               key: UniqueKey(),
    //               appBar: CustomAppbar(title: 'Details'),
    //               body: AppRefreshIndicator(
    //                 onRefresh: _con.refreshData,
    //                 child: ApiErrorWidget(),
    //               ),
    //             )
    //           : Scaffold(
    //               key: UniqueKey(),
    //               extendBodyBehindAppBar: true,
    //               appBar: CustomAppbar1(
    //                 scrollController: sc,
    //                 title: _con.data.value!.title,
    //                 actions: [
    //                   CustomCircleIconButton(
    //                     onTap: () => UserController.user.value == null
    //                         ? Get.toNamed(AppRoutes.loginScreen)
    //                         : _con.toggleFav(),
    //                     icon: Obx(
    //                       () => Image.asset(
    //                         _con.addedToFav.value
    //                             ? Images.bookmarkIconFilled
    //                             : Images.bookmarkIcon,
    //                         height: 22,
    //                         width: 22,
    //                         color: black,
    //                       ),
    //                     ),
    //                   ),
    //                   widthSpace12,
    //                 ],
    //               ),
    //               body: Obx(
    //                 () => ListView(
    //                   controller: sc,
    //                   padding: EdgeInsets.zero,
    //                   children: [
    //                     PdsImageWidget(
    //                       images: _images(_con.data.value!),
    //                       onPlayVideo: _con.data.value!.hasVideo
    //                           ? () => openPropertyVideo(_con.data.value!)
    //                           : null,
    //                     ),
    //                     Transform.translate(
    //                       offset: const Offset(0, -AppDimentions.boxRadiusXL),
    //                       child: Container(
    //                         padding: EdgeInsets.symmetric(
    //                           horizontal: AppDimentions.defaultScreenPadding,
    //                         ),
    //                         decoration: BoxDecoration(
    //                           color: AppColors.backgroundColor,
    //                           borderRadius: BorderRadius.vertical(
    //                             top: Radius.circular(AppDimentions.boxRadiusXL),
    //                           ),
    //                         ),
    //                         child: Column(
    //                           crossAxisAlignment: CrossAxisAlignment.start,
    //                           children: [
    //                             PdsHeaderWidget(con: _con),
    //                             heightSpace20,
    //                             PdsAboutWidget(con: _con),
    //                             heightSpace14,
    //                             PdsPropertyDetails(con: _con),
    //                             heightSpace10,
    //                             PdsAmenities(items: _con.data.value!.amenities),
    //                             if (_con
    //                                 .data
    //                                 .value!
    //                                 .floorPlanImage
    //                                 .isNotEmpty) ...[
    //                               heightSpace10,
    //                               PdsFloorPlan(con: _con),
    //                             ],
    //                             heightSpace10,
    //                             PdsLocationWidget(con: _con),
    //                             if (_con.data.value!.locationImage
    //                                     ?.trim()
    //                                     .isNotEmpty ??
    //                                 false) ...[
    //                               heightSpace10,
    //                               _locationImage(
    //                                 _con.data.value!.locationImage!,
    //                               ),
    //                             ],
    //                             // AppContainer(
    //                             //   height: 200,
    //                             //   child: AppNetworkImage(
    //                             //     imgUrl:
    //                             //         'https://maps.googleapis.com/maps/api/staticmap?center=${_con.data.value!.latitude},${_con.data.value!.longitude}&zoom=15&key=',
    //                             //     fit: BoxFit.cover,
    //                             //   ),
    //                             // ),
    //                             heightSpace17,
    //                             PdsSellerWidget(con: _con),
    //                           ],
    //                         ),
    //                       ),
    //                     ),
    //                     // BrokerSellerSlider(items: _brokerSellerList),
    //                     // heightSpace17,
    //                     PdsSimilarProperties(con: _con),
    //                     // Read here so that the list shows once it has loaded.
    //                     if (_con.agents.isNotEmpty) ...[
    //                       heightSpace20,
    //                       TopAgentsSlider(agents: _con.agents.toList()),
    //                     ],
    //                     heightSpace100,
    //                   ],
    //                 ),
    //               ),
    //             ),
    //     ),
    //   ),
    // );
  }
}

/// Main image, the two extra images and the gallery, without repeats.
List<String> _images(PropertyDetailsModel p) {
  final images = {
    p.mainImage,
    p.image2,
    p.image3,
    ...p.galleryImages,
  }.where((e) => e.trim().isNotEmpty).toList();
  return images.isEmpty ? [''] : images;
}

/// Location picture uploaded with the property, opened full screen on tap.
Widget _locationImage(String url) {
  return SectionWidget(
    title: 'Location Map',
    padding: EdgeInsets.zero,
    content: GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.imageViewScreen, arguments: url),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AppNetworkImage(
          imgUrl: url,
          height: 200,
          width: Get.width,
          fit: BoxFit.cover,
        ),
      ),
    ),
  );
}
