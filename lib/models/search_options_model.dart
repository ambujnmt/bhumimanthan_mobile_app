/// A `{ key, label }` choice of the search filters.
class SearchOption {
  final String key;
  final String label;

  const SearchOption({required this.key, required this.label});

  factory SearchOption.fromJson(Map<String, dynamic> json) {
    return SearchOption(
      key: json['key'].toString(),
      label: json['label'].toString(),
    );
  }
}

/// Property type of a tab. [filters] are the type based filters it supports,
/// e.g. pg -> furnishing, pg_gender; plot -> nothing.
class SearchTypeOption extends SearchOption {
  final List<String> filters;

  const SearchTypeOption({
    required super.key,
    required super.label,
    required this.filters,
  });

  factory SearchTypeOption.fromJson(Map<String, dynamic> json) {
    return SearchTypeOption(
      key: json['key'].toString(),
      label: json['label'].toString(),
      filters: List<String>.from(json['filters'] ?? []),
    );
  }
}

class SearchTabOption extends SearchOption {
  final List<SearchTypeOption> propertyTypes;

  const SearchTabOption({
    required super.key,
    required super.label,
    required this.propertyTypes,
  });

  factory SearchTabOption.fromJson(Map<String, dynamic> json) {
    return SearchTabOption(
      key: json['key'].toString(),
      label: json['label'].toString(),
      propertyTypes: ((json['property_types'] as List?) ?? [])
          .map((e) => SearchTypeOption.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class SearchBudgetOption {
  final int value;
  final String label;

  const SearchBudgetOption({required this.value, required this.label});
}

/// `data` of GET /search/options.
class SearchOptionsModel {
  final List<String> cities;
  final List<SearchTabOption> tabs;

  /// Budgets per tab key.
  final Map<String, List<SearchBudgetOption>> budgets;

  /// Choices per query param name (bedrooms, furnishing, listing_type...).
  final Map<String, List<SearchOption>> filters;

  const SearchOptionsModel({
    required this.cities,
    required this.tabs,
    required this.budgets,
    required this.filters,
  });

  factory SearchOptionsModel.fromJson(Map<String, dynamic> json) {
    List<SearchOption> choices(String key) => ((json[key] as List?) ?? [])
        .map((e) => SearchOption.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return SearchOptionsModel(
      cities: ((json['cities'] as List?) ?? [])
          .map((e) => e['name'].toString())
          .toList(),
      tabs: ((json['tabs'] as List?) ?? [])
          .map((e) => SearchTabOption.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      budgets: Map<String, dynamic>.from(json['budgets'] ?? {}).map(
        (tab, list) => MapEntry(
          tab,
          (list as List)
              .map(
                (e) => SearchBudgetOption(
                  value: num.parse(e['value'].toString()).toInt(),
                  label: e['label'].toString(),
                ),
              )
              .toList(),
        ),
      ),
      filters: {
        'listing_type': choices('listing_types'),
        for (final key in const [
          'bedrooms',
          'furnishing',
          'preferred_tenants',
          'pg_sharing',
          'pg_gender',
          'pg_meals',
        ])
          key: choices(key),
      },
    );
  }
}
