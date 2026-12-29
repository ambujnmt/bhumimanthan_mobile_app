import 'package:bhumi_manthan/controllers/fav_controller.dart';
import 'package:bhumi_manthan/views/customer_app/models/featured_property_model.dart';

import '../../../../../utils/app_imports.dart';

class FavoritesScreenController extends GetxController {
  final isLoading = true.obs;

  final perPage = '12';
  final pageNumber = 1;

  final items = <FeaturedProperty>[].obs;

  Future<void> _getData() async {
    final res = await ApiServices().get(
      '/wishlist',
      queries: {'per_page': perPage, 'page': pageNumber.toString()},
    );

    if (!res.success) return;

    items.value = JsonParser.parseList(
      res.data['data']['properties'],
      (json) => FeaturedProperty.fromJson(json),
    );
  }

  Future<void> removeFavorite(FeaturedProperty property) async {
    final index = items.indexWhere((item) => item.id == property.id);
    items.removeAt(index);
    final success = await FavController.remove(property.id);
    if (!success) {
      items.insert(index, property);
      return;
    }
    // AppToast.error('Removed from favorites');
  }

  Future<void> refreshData() async {
    isLoading(true);
    await _getData();
    isLoading(false);
  }

  @override
  void onInit() {
    super.onInit();
    refreshData();
  }
}
