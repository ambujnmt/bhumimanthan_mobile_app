import 'package:bhumi_manthan/controllers/compare_controller.dart';
import 'package:bhumi_manthan/controllers/fav_controller.dart';
import 'package:bhumi_manthan/views/customer_app/models/propertiy_details_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/compare_screen/compare_screen_controller.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/favorites_screen/favorites_screen_controller.dart';

import '../../models/nearby_agent_model.dart';
import '../../models/similar_properties_model.dart';

class PropertyDetailsScreenController extends GetxController {
  final idOrSlug = (Get.arguments?['id'])?.toString();
  final isLoading = false.obs;
  final _api = ApiServices();

  final addedToCompare = false.obs;
  final addedToFav = false.obs;

  final data = Rxn<PropertyDetailsModel>();

  final agentNumber = Rxn<String>();

  List<SimilarPropertyModel> similarItems = <SimilarPropertyModel>[];

  /// Top brokers and sellers, same list as the home screen.
  final agents = <AgentModel>[].obs;

  Future<void> _getTopAgents() async {
    final res = await _api.get('/agents/nearby', queries: {'limit': '15'});
    if (!res.success) return;
    agents.value = JsonParser.parseList<AgentModel>(
      res.data['data']['agents'],
      (json) => AgentModel.fromJson(json),
    );
  }

  Future<void> _getData() async {
    final res = await _api.get('/properties/detail/$idOrSlug');
    if (!res.success) return;
    data.value = JsonParser.tryParse(
      res.data['data']['property'],
      (j) => PropertyDetailsModel.fromJson(j),
    );

    similarItems = JsonParser.parseList(
      res.data['data']['similar_properties'],
      (json) => SimilarPropertyModel.fromJson(json),
    );

    addedToCompare.value = data.value!.isCompared;
  }

  void toggleCompare() {
    if (addedToCompare.value) {
      _removeCompare();
    } else {
      _addToCompare();
    }
  }

  Future<void> _addToCompare() async {
    addedToCompare(true);
    final success = await CompareController.add(data.value!.id);
    if (!success) {
      addedToCompare(false);
      return;
    }

    AppToast.success(
      'Added successfully.',
      actionLabel: 'Go to compare',
      onActionTap: () {
        // final mc = Get.find<MainScreenController>();
        // mc.setCurrentIndex(4);
        // Get.until((k) => k.settings.name == AppRoutes.mainScreen);
        Get.toNamed(AppRoutes.compareScreen, arguments: {'showLeading': true});
      },
    );
    findController<CompareScreenController>()?.refreshData();
  }

  Future<void> _removeCompare() async {
    addedToCompare(false);
    final success = await CompareController.remove(data.value!.id);

    if (!success) {
      addedToCompare(true);
      return;
    }

    AppToast.error('Removed successfully.');
    findController<CompareScreenController>()?.refreshData();
  }

  void toggleFav() {
    if (addedToFav.value) {
      removeFromFav();
    } else {
      addToFav();
    }
  }

  Future<void> addToFav() async {
    addedToFav(true);
    final success = await FavController.add(data.value!.id);
    if (!success) {
      addedToFav(false);
      return;
    }
    findController<FavoritesScreenController>()?.refreshData();
  }

  Future<void> removeFromFav() async {
    addedToFav(false);
    final success = await FavController.remove(data.value!.id);

    if (!success) {
      addedToFav(true);
      return;
    }
    findController<FavoritesScreenController>()?.refreshData();
  }

  Future<void> refreshData() async {
    if (idOrSlug == null) return;
    // Not waited for: the page does not need it to open.
    _getTopAgents();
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
