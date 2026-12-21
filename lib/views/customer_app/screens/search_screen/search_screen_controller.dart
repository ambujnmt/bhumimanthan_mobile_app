import 'dart:async';

import 'package:bhumi_manthan/utils/app_imports.dart';

class SearchScreenController extends GetxController {
  final _api = ApiServices();

  Map? jsonData;

  RxInt pCount = 0.obs;

  final isLoading = true.obs;

  final showFilters = false.obs;

  final textController = TextEditingController();

  final textNode = FocusNode();

  final cities = <String>[].obs;

  final localities = <String>[].obs;
  final suggestions = <SearchTag>[].obs;
  final selectedTags = <SearchTag>[].obs;

  final tabs = <SearchTab>[].obs;
  late final selectedTab = Rxn<SearchTab>();

  final pTypes = <SearchTab>[].obs;
  late final selectedType = Rxn<SearchTab>();

  final bedrooms = <SearchTab>[].obs;
  late final selectedBed = Rxn<SearchTab>();

  final furnishings = <SearchTab>[].obs;
  late final selectedFurnishing = Rxn<SearchTab>();

  final budgets = <SearchBudget>[].obs;
  final minBudget = Rxn<SearchBudget>();
  final maxBudget = Rxn<SearchBudget>();

  Future<void> _getSearchOptions() async {
    if (jsonData == null) {
      await _getSearchData();
    } else {
      _getSearchData();
    }

    cities.value = JsonParser.parseList<String>(
      jsonData?['data']['cities'].take(10).toList(),
      (d) => d['name'],
    );

    tabs.value = (jsonData!['data']['tabs'] as List)
        .map(
          (json) => SearchTab(
            key: json['key'].toString(),
            label: json['label'].toString(),
          ),
        )
        .toList();
    pTypes.value = (jsonData!['data']['property_types'] as List)
        .map(
          (json) => SearchTab(
            key: json['key'].toString(),
            label: json['label'].toString(),
          ),
        )
        .toList();
    bedrooms.value = (jsonData!['data']['bedrooms'] as List)
        .map(
          (json) => SearchTab(
            key: json['key'].toString(),
            label: json['label'].toString(),
          ),
        )
        .toList();
    furnishings.value = (jsonData!['data']['furnishing'] as List)
        .map(
          (json) => SearchTab(
            key: json['key'].toString(),
            label: json['label'].toString(),
          ),
        )
        .toList();
    if (tabs.isNotEmpty) {
      setTab(tabs.first);
    }
  }

  Future<void> _getSearchData() async {
    final res = await _api.get('/search/options');
    if (!res.success) return;
    await SearchStorage.setData(res.data);
    jsonData = SearchStorage.getData();
  }

  Future<void> _getLocalities() async {
    final city = selectedTags.firstWhereOrNull((t) => t.type == 'city');
    if (city == null) return;
    final res = await _api.get(
      '/search/city-localities',
      queries: {'city': city.title, 'type': selectedTab.value!.key},
    );
    if (!res.success) return;
    localities.value = (res.data['data']['localities'] as List)
        .map((json) => json['name'].toString())
        .toList();
  }

  Timer? _searchDebounce;
  Future<void> getSuggesttions() async {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 200), () async {
      final old = textController.text.trim();

      if (old.isEmpty) {
        suggestions.clear();
        return;
      }
      final city = selectedTags.firstWhereOrNull((t) => t.type == 'city');

      final res = await _api.get(
        '/search/suggestions',
        queries: {
          'q': old,
          if (city != null) ...{'city': city.title},
        },
      );
      if (old != textController.text || !res.success) return;
      final list = (res.data['data']['suggestions'] as List)
          .map((json) => SearchTag(type: json['type'], title: json['name']))
          .toList();
      if (selectedTags.isNotEmpty) {
        list.removeWhere((k) => k.type == 'city');
      }
      suggestions(list);
    });
  }

  void addTag(SearchTag tag) {
    selectedTags.insert(0, tag);

    if (selectedTags.length == 1) {
      localities.clear();
      _getLocalities();
    }
  }

  void removeTag(SearchTag tag) {
    selectedTags.removeWhere((r) => r == tag);
  }

  void setTab(SearchTab tab) {
    selectedTab(tab);
    updateBudgets();
  }

  void setPType(SearchTab type) {
    selectedType(type);
  }

  void setBedroom(SearchTab bed) {
    selectedBed(bed);
  }

  void setFurnishing(SearchTab fur) {
    selectedFurnishing(fur);
  }

  void updateBudgets() {
    minBudget.value = null;
    maxBudget.value = null;
    budgets.value =
        (jsonData!['data']['budgets'][selectedTab.value!.key] as List)
            .map(
              (u) =>
                  SearchBudget(value: u['value'].toString(), label: u['label']),
            )
            .toList();
  }

  Future<void> _refreshPCount() async {
    if (!showFilters.value || jsonData == null) return;

    pCount.value = await _getPropertyCount(getQueryParams());
  }

  Map<String, String> getQueryParams() {
    final q = <String, String?>{
      'type': selectedTab.value?.key,
      'city': selectedTags.firstWhereOrNull((t) => t.type == 'city')?.title,
      'localities': selectedTags
          .where((e) => e.type != 'city')
          .map((e) => e.title)
          .join(','),
      'budget_min': minBudget.value?.value,
      'budget_max': maxBudget.value?.value,
      'property_types': selectedType.value?.key,
      'bedrooms': selectedBed.value?.key,
      'furnishing': selectedFurnishing.value?.key,
    };

    return Map.fromEntries(
      q.entries
          .where((e) => e.value != null)
          .map((e) => MapEntry(e.key, e.value!)),
    );
  }

  void clearAll() {
    selectedTags.clear();
    minBudget.value = null;
    maxBudget.value = null;
    showFilters(false);
  }

  Future<int> _getPropertyCount(Map<String, String>? q) async {
    final res = await _api.get('/search/count', queries: q);
    if (!res.success) return 0;
    return res.data['data']['total'];
  }

  Future<void> refreshData() async {
    isLoading(true);
    await _getSearchOptions();
    isLoading(false);
  }

  void startListening() {
    everAll([
      selectedTab,
      showFilters,
      minBudget,
      maxBudget,
      selectedType,
      selectedBed,
      selectedFurnishing,
    ], (_) => _refreshPCount());
  }

  @override
  void onInit() {
    super.onInit();
    // textNode.requestFocus();
    jsonData = SearchStorage.getData();
    refreshData();
    startListening();
  }
}

class SearchStorage {
  static final _apiDataKey = 'api-data-key';

  static Future<void> setData(Map data) async {
    SharedPrefs.setString(_apiDataKey, jsonEncode(data));
  }

  static Map? getData() {
    final str = SharedPrefs.getString(_apiDataKey);
    if (str == null) return null;
    return jsonDecode(str);
  }
}

class SearchTag {
  final String title;
  final String type;
  SearchTag({required this.title, required this.type});
}

class SearchTab {
  final String key;
  final String label;
  SearchTab({required this.key, required this.label});
}

class SearchBudget {
  final String value;
  final String label;
  SearchBudget({required this.value, required this.label});
}
