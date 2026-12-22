import '../../../../utils/app_imports.dart';
import '../../helpers/seller_listing.dart';
import '../../models/listing_response_model.dart';

/// An enquiry, or an event registration, with the listing it is for.
class SellerEnquiry {
  final int listingId;
  final String listingTitle;
  final ListingResponse response;

  const SellerEnquiry(this.listingId, this.listingTitle, this.response);
}

/// All enquiries the seller got for one kind of listing, newest first. For
/// events these are the registrations.
class SellerEnquiriesController extends GetxController {
  final SellerListing type;

  SellerEnquiriesController(this.type);

  final enquiries = <SellerEnquiry>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final showUnreadOnly = false.obs;

  List<SellerEnquiry> get shown => showUnreadOnly.value
      ? enquiries.where((e) => !e.response.isRead).toList()
      : enquiries;

  int get unreadCount => enquiries.where((e) => !e.response.isRead).length;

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
  Future<void> refreshData() async {
    final result = type == .event
        ? await _loadRegistrations()
        : await _loadEnquiries();
    if (result == null) {
      if (enquiries.isEmpty) {
        errorMessage('Unable to load the enquiries.');
      } else {
        AppToast.error('Unable to refresh the enquiries.');
      }
      return;
    }
    result.sort(
      (a, b) => (b.response.createdAt ?? DateTime(0)).compareTo(
        a.response.createdAt ?? DateTime(0),
      ),
    );
    errorMessage('');
    enquiries.assignAll(result);
  }

  /// The backend cannot filter enquiries by kind, so all pages are read and
  /// those with a property id, or a project id, are kept.
  Future<List<SellerEnquiry>?> _loadEnquiries() async {
    final idKey = '${type.name}_id';
    final items = await _getAll('/admin/enquiries/all', 'enquiries');
    if (items == null) return null;
    return [
      for (final item in items)
        if (int.tryParse('${item[idKey]}') case final id?)
          SellerEnquiry(
            id,
            _listingTitle(item),
            ListingResponse.fromJson(item),
          ),
    ];
  }

  /// There is no list of all registrations: they come with each event.
  Future<List<SellerEnquiry>?> _loadRegistrations() async {
    final events = await _getAll('/admin/events/all', 'data');
    if (events == null) return null;
    final lists = await Future.wait([
      for (final event in events)
        if (int.tryParse('${event['id']}') case final id?)
          _getData('${type.detailEndPoint}/$id').then((record) {
            if (record == null) return null;
            final list = record['registrations'];
            final title = '${record['title'] ?? event['title'] ?? ''}'.trim();
            return [
              if (list is List)
                for (final item in list.whereType<Map>())
                  SellerEnquiry(id, title, ListingResponse.fromJson(item)),
            ];
          }),
    ]);
    if (lists.contains(null)) return null;
    return [for (final list in lists) ...?list];
  }

  /// Title of the property or project an enquiry is for.
  String _listingTitle(Map item) {
    final listing = item[type.name];
    final title =
        item['${type.name}_title'] ??
        (listing is Map ? listing['title'] ?? listing['name'] : null);
    return '${title ?? ''}'.trim();
  }

  /// Items of every page. Null when a request fails.
  Future<List<Map>?> _getAll(String endPoint, String key) async {
    final all = <Map>[];
    for (var page = 1, lastPage = 1; page <= lastPage; page++) {
      final result = await _getData(
        endPoint,
        queries: {'page': '$page', 'per_page': '100'},
      );
      if (result == null) return null;
      final list = result[key];
      if (list is List) all.addAll(list.whereType<Map>());
      final pagination = result['pagination'];
      lastPage =
          int.tryParse(
            '${pagination is Map ? pagination['last_page'] : result['last_page']}',
          ) ??
          1;
    }
    return all;
  }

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

  Future<void> openListing(SellerEnquiry enquiry) async {
    await type.openDetails(enquiry.listingId);
  }
}
