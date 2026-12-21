import 'package:bhumi_manthan/helpers/app_dialog.dart';
import 'package:bhumi_manthan/views/seller_broker_app/models/seller_property_model.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/seller_dashboard_screen_controller.dart';

import '../../../../utils/app_imports.dart';

class MyPropertiesScreenController extends GetxController {
  final properties = <SellerPropertyModel>[].obs;

  final isLoading = false.obs;
  final isMoreLoading = false.obs;
  final errorMessage = ''.obs;

  final ScrollController scrollController = ScrollController();

  int currentPage = 1;
  int lastPage = 1;
  int totalProperties = 0;

  // currentPage is the next page to load.
  bool get hasMore => currentPage <= lastPage;

  @override
  void onInit() {
    super.onInit();

    scrollController.addListener(_onScroll);

    getProperties();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;

    final position = scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      if (!isLoading.value && !isMoreLoading.value && hasMore) {
        getProperties();
      }
    }
  }

  Future<void> getProperties({bool refresh = false}) async {
    if (isLoading.value || isMoreLoading.value) return;

    if (refresh) {
      currentPage = 1;
      lastPage = 1;
      totalProperties = 0;
      properties.clear();
      errorMessage.value = '';
    }

    if (currentPage == 1) {
      isLoading.value = true;
    } else {
      isMoreLoading.value = true;
    }

    try {
      final response = await ApiServices().get(
        '/admin/properties/all',
        queries: {'page': currentPage.toString(), 'per_page': '10'},
      );

      if (!response.success) {
        errorMessage.value = 'Unable to load properties.';
        return;
      }

      final raw = response.data['data'] ?? response.data;

      if (raw is! Map) {
        errorMessage.value = 'Invalid properties response.';
        return;
      }

      final data = Map<String, dynamic>.from(raw);

      final propertyList = data['properties'] as List? ?? [];

      final paginationData = data['pagination'];

      final parsedProperties = propertyList
          .whereType<Map>()
          .map(
            (e) => SellerPropertyModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();

      if (refresh || currentPage == 1) {
        properties.assignAll(parsedProperties);
      } else {
        properties.addAll(parsedProperties);
      }

      if (paginationData is Map) {
        final pagination = PropertyPagination.fromJson(
          Map<String, dynamic>.from(paginationData),
        );

        currentPage = pagination.currentPage;
        lastPage = pagination.lastPage;
        totalProperties = pagination.total;
      } else {
        lastPage = currentPage;
      }

      // Prepare the next page.
      currentPage++;
      errorMessage.value = '';
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  Future<void> refreshProperties() async {
    await getProperties(refresh: true);
  }

  void editProperty(SellerPropertyModel property) {
    Get.toNamed(SellerRoutes.addPropertyScreen, arguments: property.id);
  }

  Future<void> deleteProperty(SellerPropertyModel property) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Delete Property',
      message:
          'Are you sure you want to delete "${property.title}"? It moves to '
          'Trash and is hidden from the website.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      negativeButtonColor: grey,
    );
    if (!isConfirmed) return;

    AppLoader.show(canClose: false);
    final res = await ApiServices().delete(
      '/admin/properties/delete/${property.id}',
      payload: {},
    );
    await AppLoader.close();
    if (!res.success) {
      AppToast.error(getErrorMessageFromRes(res.data));
      return;
    }
    AppToast.success('Property deleted successfully.');
    // Reloads from page 1, because the later pages have shifted.
    refreshProperties();
    findController<SellerDashboardController>()?.getDashboard();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }
}
