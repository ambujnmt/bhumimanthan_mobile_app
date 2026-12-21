import '../../../../utils/app_imports.dart';
import '../../helpers/seller_listing.dart';
import '../../models/listing_response_model.dart';

/// Loads one listing of the seller with the responses it got. The listing id is
/// passed as route argument.
class SellerDetailsController extends GetxController {
  final SellerListing type;

  SellerDetailsController(this.type);

  final int id = Get.arguments as int;

  final data = Rxn<Map>();
  final isLoading = true.obs;

  /// Enquiries, or registrations for an event.
  final responses = <ListingResponse>[].obs;

  /// Site visit bookings. Only properties can be booked.
  final bookings = <ListingResponse>[].obs;
  final isPerformanceLoading = true.obs;
  final hasPerformanceError = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading(true);
    await refreshData();
    isLoading(false);
  }

  /// Reloads without hiding what is already shown.
  Future<void> refreshData() =>
      Future.wait([_loadDetails(), if (type != .event) loadPerformance()]);

  Future<void> _loadDetails() async {
    final result = await _getData('${type.detailEndPoint}/$id');
    final record = type.dataKey == null ? result : result?[type.dataKey];
    if (record is! Map) {
      if (data.value != null) {
        AppToast.error('Unable to refresh the details.');
      }
      return;
    }
    data.value = record;
    if (type == .event) {
      responses.assignAll(_parse(record['registrations'], (_) => true));
      isPerformanceLoading(false);
    }
  }

  Future<void> loadPerformance() async {
    isPerformanceLoading(true);
    final results = await Future.wait([
      _getAll(
        '/admin/enquiries/all',
        'enquiries',
        (e) => '${e['${type.name}_id']}' == '$id',
      ),
      if (type == .property)
        _getAll(
          '/appointments/manage',
          'appointments',
          (e) =>
              e['bookable_type'] == 'property' &&
              '${e['bookable_id']}' == '$id',
        ),
    ]);
    // Numbers that could not be loaded must not look like zero.
    hasPerformanceError(results.contains(null));
    responses.assignAll(results.first ?? []);
    bookings.assignAll(results.length > 1 ? results[1] ?? [] : []);
    isPerformanceLoading(false);
  }

  /// The backend cannot filter by listing, so all pages are read. Null when a
  /// request fails.
  Future<List<ListingResponse>?> _getAll(
    String endPoint,
    String key,
    bool Function(Map item) test,
  ) async {
    final all = <ListingResponse>[];
    for (var page = 1, lastPage = 1; page <= lastPage; page++) {
      final result = await _getData(
        endPoint,
        queries: {'page': '$page', 'per_page': '100'},
      );
      if (result == null) return null;
      all.addAll(_parse(result[key], test));
      final pagination = result['pagination'];
      if (pagination is Map) {
        lastPage = int.tryParse('${pagination['last_page']}') ?? 1;
      }
    }
    return all;
  }

  List<ListingResponse> _parse(dynamic list, bool Function(Map item) test) => [
    if (list is List)
      for (final item in list.whereType<Map>())
        if (test(item)) ListingResponse.fromJson(item),
  ];

  /// The "data" object of a response. Null when the request fails.
  Future<Map?> _getData(String endPoint, {Map<String, String>? queries}) async {
    final res = await ApiServices().get(
      endPoint,
      queries: queries,
      skipLocation: true,
    );
    final result = res.success && res.data is Map ? res.data['data'] : null;
    return result is Map ? result : null;
  }

  Future<void> edit() async {
    await type.openEdit(id);
    if (!isClosed) refreshData();
  }
}
