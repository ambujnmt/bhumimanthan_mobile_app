import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/home_screen_controller.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/blogs_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/featured_properties.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/home_banner_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/location_city_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/luxury_perperties.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/popular_cities_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/home_screen/widgets/premium_projects.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/widgets/add_property_floating.dart';
import '../../../../widgets/top_agents_slider.dart';
import 'widgets/video_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final _con = Get.put(HomeScreenController());

  final sc = ScrollController();
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: Get.mediaQuery.padding.top),
          SizedBox(
            height: 65,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimentions.defaultScreenPadding,
                vertical: AppDimentions.screenPaddingS,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(Images.appLogo, width: 155),
                  widthSpace5,
                  LocationCityWidget(),
                ],
              ),
            ),
          ),
          ListenableBuilder(
            listenable: sc,
            builder: (context, child) {
              return Opacity(
                opacity: scrollProgressOpacity(sc, maxOffset: 50),
                child: Divider(color: grey[300], thickness: 1.5, height: 0),
              );
            },
          ),
          Expanded(
            child: Obx(
              () => AppRefreshIndicator(
                onRefresh: _con.refreshData,
                child: _con.isLoading.value
                    ? AppLoader.widget()
                    : ListView(
                        controller: sc,
                        padding: EdgeInsets.zero,
                        children: [
                          heightSpace10,
                          InkWell(
                            onTap: () =>
                                Get.toNamed(AppRoutes.propertySearchScreen),
                            child: AppContainer(
                              height: 53,
                              borderColor: grey.shade300,
                              borderRadius: AppDimentions.boxRadiusL,
                              margin: EdgeInsets.symmetric(
                                horizontal: AppDimentions.defaultScreenPadding,
                              ),
                              child: Row(
                                children: [
                                  Image.asset(
                                    Images.searchIcon,
                                    height: 20,
                                    width: 20,
                                  ),
                                  widthSpace10,
                                  Expanded(
                                    child: CustomText.kText(
                                      'Search apartments, societies, builders...',
                                      color: grey.shade500,
                                      weight: FontWeight.w600,
                                      lines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          heightSpace15,
                          HomeBannerSlider(),
                          if (_con.categories.isNotEmpty)
                            SectionWidget(
                              title: 'Categories',
                              content: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                      AppDimentions.defaultScreenPadding,
                                ),
                                child: SizedBox(
                                  width: Get.width,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      spacing: 10,
                                      children: _con.categories
                                          .map(
                                            (c) => InkWell(
                                              onTap: () => Get.toNamed(
                                                AppRoutes.categoryDetails,
                                                arguments: {'data': c},
                                              ),
                                              child: AppContainer(
                                                borderColor: grey.shade300,
                                                padding: EdgeInsets.symmetric(
                                                  vertical: AppDimentions
                                                      .screenPaddingXS,
                                                  horizontal: AppDimentions
                                                      .screenPaddingS,
                                                ),
                                                child: CustomText.kText(
                                                  c.name,
                                                  weight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          heightSpace20,
                          FeaturedProperties(),
                          heightSpace20,
                          PremiumProjects(),
                          heightSpace20,
                          PopularCitiesWidget(),
                          heightSpace20,
                          LuxuryPerperties(),
                          heightSpace20,
                          BlogsWidget(),
                          heightSpace20,
                          TopAgentsSlider(agents: _con.agents),
                          heightSpace20,
                          VideoSection(videos: _con.videos),
                          heightSpace100,
                          heightSpace70,
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Obx(
        () => UserController.isSeller() || UserController.user.value == null
            ? IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (UserController.user.value == null)
                      CustomFloating(
                        text: 'Login',
                        icon: Icons.login_outlined,
                        onTap: () => Get.toNamed(AppRoutes.loginScreen),
                      ),
                    heightSpace10,
                    CustomFloating(
                      text: 'Post Property Free',
                      onTap: () => Get.toNamed(
                        UserController.isSeller()
                            ? SellerRoutes.addPropertyScreen
                            : AppRoutes.loginScreen,
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox.shrink(),
      ),
    );
  }
}
