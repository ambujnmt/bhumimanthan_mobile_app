import 'package:bhumi_manthan/geo_location/location_helper.dart';

import '../../../../../../utils/app_imports.dart';

class LocationCityWidget extends StatefulWidget {
  const LocationCityWidget({super.key});

  @override
  State<LocationCityWidget> createState() => _LocationCityWidgetState();
}

class _LocationCityWidgetState extends State<LocationCityWidget> {
  final location = LocationController.currentLocation;

  Future<void> _askPermission() async {
    final success = await LocationHelper.requestLocationPermission();
    if (!success) return;
    LocationController.init();
  }

  @override
  void initState() {
    super.initState();
    LocationController.init();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Obx(
            () => AppFadeAnimatedSwitcher(
              child: location.value == null
                  ? SizedBox.shrink()
                  : InkWell(
                      onTap: () => _askPermission(),
                      child: AppContainer(
                        height: 35,
                        borderRadius: AppDimentions.boxRadiusS,
                        color: fromHex('fef5ed'),
                        padding: EdgeInsets.all(AppDimentions.screenPaddingXS),
                        child: IntrinsicWidth(
                          child: Row(
                            children: [
                              Icon(
                                Icons.my_location,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              widthSpace5,
                              Expanded(
                                child: CustomText.kText(
                                  location.value!.city,
                                  size: 12,
                                  lines: 1,
                                  weight: FontWeight.w700,
                                  align: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          // widthSpace10,
          // AppContainer(
          //   width: 37,
          //   height: 37,
          //   shape: BoxShape.circle,
          //   padding: EdgeInsets.all(
          //     AppDimentions.screenPaddingXS,
          //   ),
          //   child: Image.asset(Images.alertIcon),
          // ),
        ],
      ),
    );
  }
}
