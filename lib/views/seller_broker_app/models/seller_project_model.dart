class SellerProjectModel {
  final int id;
  final String name;
  final String slug;
  final String builderName;
  final String location;
  final String city;
  final String state;
  final String? startingPrice;
  final String? priceLabel;
  final String configuration;
  final String description;
  final String? image;
  final List<String> galleryImages;
  final String? link;
  final String launchStatus;
  final bool isActive;
  final String approvalStatus;
  final String? approvalNote;
  final DateTime? createdAt;
  final ProjectCreator? creator;

  SellerProjectModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.builderName,
    required this.location,
    required this.city,
    required this.state,
    required this.configuration,
    required this.description,
    required this.launchStatus,
    required this.isActive,
    required this.approvalStatus,
    required this.galleryImages,
    this.startingPrice,
    this.priceLabel,
    this.image,
    this.link,
    this.approvalNote,
    this.createdAt,
    this.creator,
  });

  factory SellerProjectModel.fromJson(Map<String, dynamic> json) {
    return SellerProjectModel(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      builderName: json['builder_name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      startingPrice: json['starting_price']?.toString(),
      priceLabel: json['price_label']?.toString(),
      configuration: json['configuration']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString(),
      galleryImages: _toStringList(json['gallery_images']),
      link: json['link']?.toString(),
      launchStatus: json['launch_status']?.toString() ?? '',
      isActive:
          json['is_active'] == true || json['is_active']?.toString() == '1',
      approvalStatus: json['approval_status']?.toString() ?? '',
      approvalNote: json['approval_note']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      creator: json['creator'] is Map
          ? ProjectCreator.fromJson(_toMap(json['creator']))
          : null,
    );
  }
}

class ProjectCreator {
  final int id;
  final String name;
  final String email;
  final String role;

  ProjectCreator({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory ProjectCreator.fromJson(Map<String, dynamic> json) {
    return ProjectCreator(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}

int _toInt(dynamic value) {
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

Map<String, dynamic> _toMap(dynamic value) {
  return Map<String, dynamic>.from(value as Map);
}

List<String> _toStringList(dynamic value) {
  if (value is! List) return [];
  return value.map((e) => e.toString()).toList();
}
