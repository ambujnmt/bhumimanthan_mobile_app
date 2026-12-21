import 'package:bhumi_manthan/views/customer_app/models/search_options_model.dart';
import 'package:bhumi_manthan/views/customer_app/models/search_property_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/search_screen/search_screen_controller.dart'
    show SearchStorage;

class SearchResultsScreenController extends GetxController {
  final queries = (Get.arguments as Map<String, String>?) ?? {};

  final _api = ApiServices();

  final isLoading = true.obs;
  final hasError = false.obs;

  final items = <SearchPropertyModel>[].obs;

  /// "nearest" needs the user location, which ApiServices adds when saved.
  late final sorts = JsonParser.parseList(
    SearchStorage.getData()?['data']?['sort'],
    SearchOption.fromJson,
  ).where((s) => s.key != 'nearest' || _hasLocation).toList();

  bool get _hasLocation => LocationController.currentLocation.value != null;

  final sort = 'newest'.obs;

  void setSort(String key) {
    if (key == sort.value) return;
    sort.value = key;
    refreshData();
  }

  /// Changes on every refresh, so late responses of the old list are ignored.
  int _listId = 0;

  Future<bool> _getData() async {
    final listId = _listId;
    final res = await _api.get(
      '/search/properties',
      queries: {
        ...queries,
        ...{
          'sort': sort.value,
          'page': (pagination.currentPage + 1).toString(),
          'per_page': pagination.perPage.toString(),
        },
      },
    );
    if (listId != _listId) return true;
    if (!res.success) return false;
    items.addAll(
      JsonParser.parseList(
        res.data['data']['properties'],
        (json) => SearchPropertyModel.fromJson(json),
      ),
    );
    final paginationJson = res.data['data']['pagination'];
    pagination =
        JsonParser.tryParse(
          paginationJson,
          (json) => PaginationModel.fromJson(json),
        ) ??
        PaginationModel();
    return true;
  }

  Future<void> refreshData() async {
    final listId = ++_listId;
    isLoading(true);
    hasError(false);
    hasPaginationError(false);
    items.clear();
    pagination = PaginationModel();
    final ok = await _getData();
    if (listId != _listId) return;
    hasError(!ok);
    isLoading(false);
  }

  @override
  void onInit() {
    super.onInit();
    _startListener();
    refreshData();
  }

  final isLoadingMore = false.obs;
  final scrollController = ScrollController();
  final hasPaginationError = false.obs;
  var pagination = PaginationModel();

  Future<void> _loadMore() async {
    isLoadingMore(true);
    hasPaginationError.value = !await _getData();
    isLoadingMore(false);
  }

  void _startListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent) {
        _onScrollEnds();
      }
    });
  }

  void _onScrollEnds() {
    final currentPage = pagination.currentPage;
    final lastPage = pagination.lastPage;
    debugPrint('\nPagination:\ncurrent page:$currentPage\nlast page:$lastPage');

    if (isLoadingMore.value) {
      debugPrint('Pagination: Skip more loading, already loading more');
      return;
    }
    if (currentPage >= lastPage) {
      debugPrint('Pagination: Skip more loading, reached last page');
      return;
    }
    debugPrint('Pagination: Loading more...');
    _loadMore();
  }

  @override
  void onClose() {
    super.onClose();
    scrollController.dispose();
  }
}
