import 'dart:async';

import 'package:bhumi_manthan/geo_location/location_helper.dart';
import 'package:bhumi_manthan/views/customer_app/models/search_options_model.dart';
import 'package:bhumi_manthan/views/customer_app/models/search_suggestions_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/search_screen/search_screen_controller.dart'
    show SearchStorage;

class PropertySearchScreenController extends GetxController {
  /// Extra tab of this screen, it is not a tab of the API.
  static const propertyIdTab = 'property-id';

  /// Filters whose visibility depends on the selected property types.
  static const _typeBasedFilters = [
    'bedrooms',
    'furnishing',
    'preferred_tenants',
    'pg_sharing',
    'pg_gender',
    'pg_meals',
  ];

  final _api = ApiServices();

  final isLoading = true.obs;
  final options = Rxn<SearchOptionsModel>();

  // ---------------------------------------------------------------- Selection
  final tabKey = ''.obs;
  final city = RxnString();
  final localities = <String>[].obs;

  /// Free text / builder name, sent as `q`.
  final keyword = RxnString();
  final minBudget = RxnInt();
  final maxBudget = RxnInt();

  /// Selected keys per query param (property_types, bedrooms...).
  final selected = <String, List<String>>{}.obs;

  bool get isPropertyIdTab => tabKey.value == propertyIdTab;

  bool get hasSelection =>
      city.value != null ||
      keyword.value != null ||
      minBudget.value != null ||
      maxBudget.value != null ||
      selected.values.any((v) => v.isNotEmpty);

  SearchTabOption? get currentTab =>
      options.value?.tabs.firstWhereOrNull((t) => t.key == tabKey.value);

  List<SearchTypeOption> get propertyTypes => currentTab?.propertyTypes ?? [];

  List<SearchBudgetOption> get budgets =>
      options.value?.budgets[tabKey.value] ?? [];

  /// Filters supported by the selected types. With no type selected: those of
  /// the whole tab, without the PG only ones.
  List<String> get visibleFilters {
    final picked = selected['property_types'] ?? [];
    final supported = propertyTypes
        .where((t) => picked.isEmpty || picked.contains(t.key))
        .expand((t) => t.filters)
        .where((f) => picked.isNotEmpty || !f.startsWith('pg_'))
        .toSet();
    return _typeBasedFilters.where(supported.contains).toList();
  }

  // ------------------------------------------------------------ Search options
  Future<void> loadOptions() async {
    _setOptions(SearchStorage.getData());
    isLoading(options.value == null);

    final res = await _api.get('/search/options');
    if (isClosed) return;
    if (res.success) {
      await SearchStorage.setData(res.data);
      _setOptions(res.data);
    }
    isLoading(false);
    _refreshCount();
  }

  void _setOptions(Map? json) {
    final data = JsonParser.tryParse(
      json?['data'],
      SearchOptionsModel.fromJson,
    );
    if (data == null || data.tabs.isEmpty) return;
    options.value = data;
    if (tabKey.isEmpty) tabKey.value = data.tabs.first.key;
  }

  // ------------------------------------------------------------------ Changes
  void setTab(String key) {
    if (key == tabKey.value) return;
    final wasPropertyId = isPropertyIdTab;
    tabKey.value = key;
    // Types and budgets are different in every tab.
    selected.remove('property_types');
    minBudget.value = null;
    maxBudget.value = null;
    if (wasPropertyId || isPropertyIdTab) clearText();
    if (query.isNotEmpty) onTextChanged(textController.text);
    _onSelectionChanged(areaChanged: true);
  }

  void selectPlace(SearchPlace place) {
    if (place.isCity) {
      if (city.value != place.name) localities.clear();
      city.value = place.name;
    } else {
      if (place.city.isNotEmpty && place.city != city.value) {
        localities.clear();
        city.value = place.city;
      }
      if (!localities.contains(place.name)) localities.add(place.name);
    }
    clearText();
    _onSelectionChanged(areaChanged: true);
  }

  void removeCity() {
    city.value = null;
    localities.clear();
    _onSelectionChanged(areaChanged: true);
  }

  void removeLocality(String name) {
    localities.remove(name);
    _onSelectionChanged(areaChanged: true);
  }

  void setKeyword(String? text) {
    keyword.value = text;
    clearText();
    _onSelectionChanged();
  }

  void toggleFilter(String param, String key) {
    final keys = [...?selected[param]];
    keys.contains(key) ? keys.remove(key) : keys.add(key);
    selected[param] = keys;
    _onSelectionChanged();
  }

  /// The API rejects max < min, so the other side is cleared in that case.
  void setMinBudget(int? value) {
    minBudget.value = value;
    final max = maxBudget.value;
    if (value != null && max != null && max < value) maxBudget.value = null;
    _onSelectionChanged();
  }

  void setMaxBudget(int? value) {
    maxBudget.value = value;
    final min = minBudget.value;
    if (value != null && min != null && min > value) minBudget.value = null;
    _onSelectionChanged();
  }

  void clearAll() {
    city.value = null;
    localities.clear();
    keyword.value = null;
    minBudget.value = null;
    maxBudget.value = null;
    selected.clear();
    clearText();
    _onSelectionChanged(areaChanged: true);
  }

  void _onSelectionChanged({bool areaChanged = false}) {
    if (areaChanged) _loadAreas();
    _refreshCount();
  }

  // ------------------------------------------------------------- Query params
  Map<String, String> getQueryParams() {
    return _toQueries({
      'type': tabKey.value,
      'city': city.value,
      'localities': localities.toList(),
      'q': keyword.value,
      'budget_min': minBudget.value,
      'budget_max': maxBudget.value,
      for (final param in ['property_types', 'listing_type', ...visibleFilters])
        param: selected[param],
    });
  }

  /// Lists go as `key[0]=..&key[1]=..`: locality names can contain commas.
  Map<String, String> _toQueries(Map<String, dynamic> filters) {
    final queries = <String, String>{};
    filters.forEach((key, value) {
      if (value is List) {
        for (var i = 0; i < value.length; i++) {
          queries['$key[$i]'] = value[i].toString();
        }
      } else if (value != null) {
        queries[key] = value.toString();
      }
    });
    return queries;
  }

  // -------------------------------------------------------------------- Count
  /// Null while loading or when the API fails.
  final count = RxnInt();
  Timer? _countDebounce;
  int _countRequest = 0;

  void _refreshCount() {
    _countDebounce?.cancel();
    final request = ++_countRequest;
    count.value = null;
    if (isPropertyIdTab || tabKey.isEmpty) return;
    _countDebounce = Timer(const Duration(milliseconds: 300), () async {
      final res = await _api.get('/search/count', queries: getQueryParams());
      if (isClosed || request != _countRequest || !res.success) return;
      count.value = res.data['data']['total'];
    });
  }

  // --------------------------------------------------------- Area suggestions
  final areaTitle = ''.obs;
  final areas = <SearchPlace>[].obs;
  int _areaRequest = 0;

  /// Popular localities of the city, or the ones near the picked localities.
  Future<void> _loadAreas() async {
    final request = ++_areaRequest;
    areas.clear();
    final name = city.value;
    if (name == null || isPropertyIdTab) return;

    final hasLocality = localities.isNotEmpty;
    final res = await _api.get(
      hasLocality ? '/search/similar-localities' : '/search/suggest',
      queries: _toQueries({
        'city': name,
        'type': tabKey.value,
        'limit': 10,
        if (hasLocality) 'localities': localities.toList(),
      }),
    );
    if (isClosed || request != _areaRequest || !res.success) return;
    areaTitle.value = hasLocality
        ? 'Also look in'
        : 'Popular localities in $name';
    areas.value = JsonParser.parseList(
      res.data['data']['localities'],
      (json) => SearchPlace.fromJson(json),
    );
  }

  /// All localities of the city. Null when the API fails.
  Future<List<SearchPlace>?> getCityLocalities(String text) async {
    final res = await _api.get(
      '/search/city-localities',
      queries: {
        'city': city.value ?? '',
        'type': tabKey.value,
        if (text.isNotEmpty) 'q': text,
      },
    );
    if (!res.success) return null;
    return JsonParser.parseList(
      res.data['data']['localities'],
      (json) => SearchPlace.fromJson(json),
    );
  }

  // ------------------------------------------------------------------ Near me
  final isLocating = false.obs;

  Future<void> useCurrentLocation() async {
    if (isLocating.value) return;
    isLocating(true);
    try {
      final position = await LocationHelper.getCurrentLocation();
      if (isClosed || position == null) return;
      final res = await _api.get(
        '/search/near-me',
        queries: {
          'latitude': position.latitude.toString(),
          'longitude': position.longitude.toString(),
          'radius': '25',
          'type': tabKey.value,
        },
      );
      if (isClosed) return;
      if (!res.success) {
        // 404: nothing near the user, the API message explains it.
        AppToast.error(
          res.code == 404
              ? getErrorMessageFromRes(res.data)
              : 'Unable to search near you. Please try again.',
        );
        return;
      }

      final data = res.data['data'];
      city.value = data['city']['name'];
      final locality = data['locality']?['name'];
      localities.value = [if (locality != null) locality.toString()];
      clearText();
      _areaRequest++;
      areaTitle.value = 'Localities near you';
      areas.value = JsonParser.parseList(
        data['nearby_localities'],
        (json) => SearchPlace.fromJson(json),
      );
      _refreshCount();
    } finally {
      isLocating(false);
    }
  }

  // --------------------------------------------------- Typing: suggestions, ID
  final textController = TextEditingController();

  /// Trimmed text of the search box.
  final query = ''.obs;
  final isSearching = false.obs;
  final searchFailed = false.obs;
  final suggestions = const SearchSuggestionsModel().obs;
  final lookupResults = <PropertyLookupModel>[].obs;
  Timer? _typingDebounce;
  int _typingRequest = 0;

  void clearText() {
    textController.clear();
    onTextChanged('');
  }

  void onTextChanged(String value) {
    _typingDebounce?.cancel();
    final request = ++_typingRequest;
    query.value = value.trim();
    searchFailed(false);

    // The lookup API needs at least 3 characters.
    if (query.isEmpty || (isPropertyIdTab && query.value.length < 3)) {
      isSearching(false);
      suggestions.value = const SearchSuggestionsModel();
      lookupResults.clear();
      return;
    }
    isSearching(true);
    _typingDebounce = Timer(
      const Duration(milliseconds: 350),
      () => _search(request),
    );
  }

  void retrySearch() => onTextChanged(textController.text);

  /// Keyboard "search": best match of the text, else a plain text search.
  Future<void> submitText() async {
    if (query.isEmpty || isPropertyIdTab) return;
    if (isSearching.value) {
      _typingDebounce?.cancel();
      final request = ++_typingRequest;
      await _search(request);
      if (isClosed || request != _typingRequest) return;
    }
    final data = suggestions.value;
    final text = query.value.toLowerCase();
    final place = [
      ...data.cities,
      ...data.localities,
    ].firstWhereOrNull((p) => p.name.toLowerCase() == text);
    if (place != null) {
      selectPlace(place);
    } else if (data.searches.isNotEmpty) {
      openSmartSearch(data.searches.first);
    } else {
      setKeyword(query.value);
    }
  }

  Future<void> _search(int request) async {
    final ok = isPropertyIdTab
        ? await _lookupProperty(request)
        : await _loadSuggestions(request);
    if (isClosed || request != _typingRequest) return;
    searchFailed(!ok);
    isSearching(false);
  }

  Future<bool> _lookupProperty(int request) async {
    final res = await _api.get(
      '/properties/lookup',
      queries: {'q': query.value},
    );
    if (isClosed || request != _typingRequest || !res.success) return false;
    lookupResults.value = JsonParser.parseList(
      res.data['data']['properties'],
      PropertyLookupModel.fromJson,
    );
    return true;
  }

  Future<bool> _loadSuggestions(int request) async {
    final queries = {
      'q': query.value,
      'type': tabKey.value,
      'city': ?city.value,
    };
    final [grouped, flat] = await Future.wait([
      _api.get('/search/autocomplete', queries: {...queries, 'limit': '6'}),
      _api.get('/search/suggestions', queries: {...queries, 'limit': '10'}),
    ]);
    if (isClosed || request != _typingRequest) return false;
    // Never keep the suggestions of an older text.
    suggestions.value = SearchSuggestionsModel.fromJson(
      grouped.success ? Map<String, dynamic>.from(grouped.data['data']) : {},
      more: flat.success
          ? JsonParser.parseList(
              flat.data['data']['suggestions'],
              (json) => SearchPlace.fromJson(json),
            )
          : [],
    );
    // With autocomplete down, an empty list would look like "no match".
    return grouped.success || suggestions.value.more.isNotEmpty;
  }

  // --------------------------------------------------------------- Navigation
  void openResults() => _openResults(getQueryParams());

  /// Sends the ready filters as they are, and shows them in the form so the
  /// user can refine them after coming back.
  void openSmartSearch(SmartSearch search) {
    final filters = search.filters;
    List<String> list(String key) =>
        ((filters[key] as List?) ?? []).map((e) => e.toString()).toList();

    if (filters['type'] != null) tabKey.value = filters['type'].toString();
    city.value = filters['city']?.toString();
    localities.value = list('localities');
    keyword.value = filters['q']?.toString();
    minBudget.value = int.tryParse('${filters['budget_min']}');
    maxBudget.value = int.tryParse('${filters['budget_max']}');
    selected.value = {
      for (final param in [
        'property_types',
        'listing_type',
        ..._typeBasedFilters,
      ])
        param: list(param),
    };
    clearText();
    _onSelectionChanged(areaChanged: true);
    _openResults(_toQueries(filters));
  }

  void openProject(ProjectSuggestion project) => Get.toNamed(
    AppRoutes.projectDetailsScreen,
    arguments: {'id': project.slug},
  );

  void openProperty(PropertyLookupModel property) => Get.toNamed(
    AppRoutes.propertyDetailsScreen,
    arguments: {'id': property.id},
  );

  void _openResults(Map<String, String> queries) =>
      Get.toNamed(AppRoutes.searchResultsScreen, arguments: queries);

  @override
  void onInit() {
    super.onInit();
    loadOptions();
  }

  @override
  void onClose() {
    _countDebounce?.cancel();
    _typingDebounce?.cancel();
    textController.dispose();
    super.onClose();
  }
}
