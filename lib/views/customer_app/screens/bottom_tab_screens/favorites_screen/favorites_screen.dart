import '../../../../../utils/app_imports.dart';
import '../../all_featured_properties_screen/widgets/afs_card_widget.dart';
import 'favorites_screen_controller.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with AutomaticKeepAliveClientMixin {
  final _con = Get.put(FavoritesScreenController());

  final sc = ScrollController();

  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: CustomAppbar(
        scrollController: sc,
        title: 'Favorites',
        showLeading: false,
      ),
      body: Obx(
        () => UserController.user.value == null
            ? ApiErrorWidget(
                title: 'Hello, Welcome to Bhumi manthan',
                message: 'Please login or register to access your favorites',
                buttonText: 'Login/Register',
                icon: Icons.login_outlined,
                button: CustomButton(
                  text: 'Login/Register',
                  onTap: () => Get.toNamed(AppRoutes.loginScreen),
                ),
              )
            : AppRefreshIndicator(
                onRefresh: _con.refreshData,
                child: _con.isLoading.value
                    ? AppLoader.widget()
                    : _con.items.isEmpty
                    ? NoDataAvailable(
                        title: 'No Favorites Yet',
                        message:
                            'Save properties you love by tapping the heart icon. '
                            'They will appear here for easy access.',
                      )
                    : ListView.separated(
                        controller: sc,
                        padding: EdgeInsets.all(
                          AppDimentions.defaultScreenPadding,
                        ),
                        itemCount: _con.items.length,
                        separatorBuilder: (_, _) => heightSpace10,
                        itemBuilder: (context, index) {
                          final item = _con.items[index];
                          return FeaturedPropertyCard(
                            label: 'FAVORITE',
                            property: item,
                            onRemove: () => _con.removeFavorite(item),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
