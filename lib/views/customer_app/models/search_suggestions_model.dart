import '../../../helpers/json_parser.dart';

/// A city or a locality. [city] is empty when the API answers for one city.
class SearchPlace {
  final String name;
  final String city;
  final bool isCity;
  final int? propertiesCount;

  const SearchPlace({
    required this.name,
    this.city = '',
    this.isCity = false,
    this.propertiesCount,
  });

  factory SearchPlace.fromJson(
    Map<String, dynamic> json, {
    bool isCity = false,
  }) {
    return SearchPlace(
      name: json['name'].toString(),
      city: json['city']?.toString() ?? '',
      isCity: isCity || json['type'] == 'city',
      propertiesCount: json['properties_count'],
    );
  }

  bool isSameAs(SearchPlace other) =>
      isCity == other.isCity &&
      name == other.name &&
      (isCity || city == other.city);
}

/// Ready search, e.g. "3 BHK Flats for Sale in Noida".
class SmartSearch {
  final String label;
  final Map<String, dynamic> filters;
  final int? propertiesCount;

  const SmartSearch({
    required this.label,
    required this.filters,
    this.propertiesCount,
  });

  factory SmartSearch.fromJson(Map<String, dynamic> json) {
    return SmartSearch(
      label: json['label'].toString(),
      filters: Map<String, dynamic>.from(json['filters']),
      propertiesCount: json['properties_count'],
    );
  }
}

class ProjectSuggestion {
  final String name;
  final String slug;
  final String place;

  const ProjectSuggestion({
    required this.name,
    required this.slug,
    required this.place,
  });

  factory ProjectSuggestion.fromJson(Map<String, dynamic> json) {
    return ProjectSuggestion(
      name: json['name'].toString(),
      slug: (json['slug'] ?? json['id']).toString(),
      place: [
        json['location'],
        json['city'],
      ].where((e) => e != null && e != '').join(', '),
    );
  }
}

class BuilderSuggestion {
  final String name;
  final int? projectsCount;

  const BuilderSuggestion({required this.name, this.projectsCount});

  factory BuilderSuggestion.fromJson(Map<String, dynamic> json) {
    return BuilderSuggestion(
      name: json['name'].toString(),
      projectsCount: json['projects_count'],
    );
  }
}

/// `data` of GET /search/autocomplete, plus [more] from /search/suggestions.
class SearchSuggestionsModel {
  final List<SmartSearch> searches;
  final List<SearchPlace> cities;
  final List<SearchPlace> localities;
  final List<ProjectSuggestion> projects;
  final List<BuilderSuggestion> builders;
  final List<SearchPlace> more;

  const SearchSuggestionsModel({
    this.searches = const [],
    this.cities = const [],
    this.localities = const [],
    this.projects = const [],
    this.builders = const [],
    this.more = const [],
  });

  factory SearchSuggestionsModel.fromJson(
    Map<String, dynamic> json, {
    List<SearchPlace> more = const [],
  }) {
    final cities = JsonParser.parseList(
      json['cities'],
      (e) => SearchPlace.fromJson(e, isCity: true),
    );
    final localities = JsonParser.parseList(
      json['localities'],
      (e) => SearchPlace.fromJson(e),
    );
    return SearchSuggestionsModel(
      searches: JsonParser.parseList(json['searches'], SmartSearch.fromJson),
      cities: cities,
      localities: localities,
      projects: JsonParser.parseList(
        json['projects'],
        ProjectSuggestion.fromJson,
      ),
      builders: JsonParser.parseList(
        json['builders'],
        BuilderSuggestion.fromJson,
      ),
      more: more
          .where((m) => ![...cities, ...localities].any(m.isSameAs))
          .toList(),
    );
  }

  bool get isEmpty =>
      searches.isEmpty &&
      cities.isEmpty &&
      localities.isEmpty &&
      projects.isEmpty &&
      builders.isEmpty &&
      more.isEmpty;
}

/// Item of GET /properties/lookup.
class PropertyLookupModel {
  final int id;
  final String propertyId;
  final String title;
  final String mainImage;
  final String price;
  final String listingType;
  final String place;

  const PropertyLookupModel({
    required this.id,
    required this.propertyId,
    required this.title,
    required this.mainImage,
    required this.price,
    required this.listingType,
    required this.place,
  });

  factory PropertyLookupModel.fromJson(Map<String, dynamic> json) {
    return PropertyLookupModel(
      id: json['id'],
      propertyId: json['property_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      mainImage: json['main_image']?.toString() ?? '',
      price: json['price']?.toString() ?? '',
      listingType: json['listing_type']?.toString() ?? '',
      place: [
        json['location'],
        json['city'],
      ].where((e) => e != null && e != '').join(', '),
    );
  }
}
