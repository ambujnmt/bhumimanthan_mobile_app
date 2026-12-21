class SellerPropertyModel {
  final int id;
  final String propertyId;
  final String title;
  final String propertyType;
  final String listingType;
  final String price;
  final String location;
  final String city;
  final String? mainImage;
  final bool isActive;
  final String approvalStatus;
  final String? configuration;
  final int? bedrooms;
  final int? bathrooms;
  final String? furnishing;
  final String? categoryName;
  final String? subCategoryName;
  final String? agentName;
  final String? agentType;

  SellerPropertyModel({
    required this.id,
    required this.propertyId,
    required this.title,
    required this.propertyType,
    required this.listingType,
    required this.price,
    required this.location,
    required this.city,
    required this.isActive,
    required this.approvalStatus,
    this.mainImage,
    this.configuration,
    this.bedrooms,
    this.bathrooms,
    this.furnishing,
    this.categoryName,
    this.subCategoryName,
    this.agentName,
    this.agentType,
  });

  factory SellerPropertyModel.fromJson(Map<String, dynamic> json) {
    return SellerPropertyModel(
      id: int.tryParse('${json['id']}') ?? 0,
      propertyId: json['property_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      propertyType: json['property_type']?.toString() ?? '',
      listingType: json['listing_type']?.toString() ?? '',
      price: json['price']?.toString() ?? '0',
      location: json['location']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      mainImage: json['main_image']?.toString(),
      isActive:
          json['is_active'] == true || json['is_active']?.toString() == '1',
      approvalStatus: json['approval_status']?.toString() ?? '',
      configuration: json['configuration']?.toString(),
      bedrooms: int.tryParse('${json['bedrooms']}'),
      bathrooms: int.tryParse('${json['bathrooms']}'),
      furnishing: json['furnishing']?.toString(),
      categoryName: json['category'] is Map
          ? json['category']['name']?.toString()
          : null,
      subCategoryName: json['sub_category'] is Map
          ? json['sub_category']['name']?.toString()
          : null,
      agentName: json['agent_name']?.toString(),
      agentType: json['agent_type']?.toString(),
    );
  }
}

class PropertyPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PropertyPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PropertyPagination.fromJson(Map<String, dynamic> json) {
    return PropertyPagination(
      currentPage: int.tryParse('${json['current_page']}') ?? 1,
      lastPage: int.tryParse('${json['last_page']}') ?? 1,
      perPage: int.tryParse('${json['per_page']}') ?? 30,
      total: int.tryParse('${json['total']}') ?? 0,
    );
  }
}
