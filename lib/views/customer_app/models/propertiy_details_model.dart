class PropertyDetailsModel {
  final int id;
  final String propertyId;
  final String title;
  final String slug;
  final String propertyType;
  final String listingType;
  final String configuration;
  final String status;
  final bool isActive;
  final bool isFeatured;
  final bool isLuxury;
  final String? badge;
  final String price;
  final String pricePerSqft;
  final String location;
  final String city;
  final String state;
  final String description;
  final String superArea;
  final int bedrooms;
  final int bathrooms;
  final String parking;
  final String floor;
  final int totalFloors;
  final String facing;
  final String furnishing;
  final String? ageOfProperty;
  final String? ownership;
  final String balconies;
  final String project;
  final String agentName;
  final String agentType;
  final String agentExperience;
  final String? agentImage;
  final String agentPhone;
  final bool agentVerified;
  final String mainImage;
  final String image2;
  final String image3;
  final List<String> galleryImages;
  final String floorPlanImage;
  final String? locationImage;
  final List<String> amenities;
  final String latitude;
  final String longitude;
  final String? rapidMetroDistance;
  final String? schoolDistance;
  final String? hospitalDistance;
  final Creator creator;
  final bool isCompared;
  final String createdAt;
  final int createdBy;

  final String reraNumber;
  final String category;
  final String subCategory;
  final String carpetArea;
  final String plotArea;

  /// For rent and PG listings.
  final String securityDeposit;
  final String maintenanceCharges;
  final String availableFrom;
  final String preferredTenants;
  final String pgSharing;
  final String pgGender;
  final String pgMeals;

  /// Uploaded video file, and a video link (usually YouTube). Both optional.
  final String videoFile;
  final String videoUrl;

  const PropertyDetailsModel({
    required this.id,
    required this.propertyId,
    required this.title,
    required this.slug,
    required this.propertyType,
    required this.listingType,
    required this.configuration,
    required this.status,
    required this.isActive,
    required this.isFeatured,
    required this.isLuxury,
    this.badge,
    required this.price,
    required this.pricePerSqft,
    required this.location,
    required this.city,
    required this.state,
    required this.description,
    required this.superArea,
    required this.bedrooms,
    required this.bathrooms,
    required this.parking,
    required this.floor,
    required this.totalFloors,
    required this.facing,
    required this.furnishing,
    this.ageOfProperty,
    this.ownership,
    required this.balconies,
    required this.project,
    required this.agentName,
    required this.agentType,
    required this.agentExperience,
    this.agentImage,
    required this.agentPhone,
    required this.agentVerified,
    required this.mainImage,
    required this.image2,
    required this.image3,
    this.galleryImages = const [],
    required this.floorPlanImage,
    this.locationImage,
    this.amenities = const [],
    required this.latitude,
    required this.longitude,
    this.rapidMetroDistance,
    this.schoolDistance,
    this.hospitalDistance,
    required this.isCompared,
    required this.creator,
    required this.createdAt,
    required this.createdBy,
    this.reraNumber = '',
    this.category = '',
    this.subCategory = '',
    this.carpetArea = '',
    this.plotArea = '',
    this.securityDeposit = '',
    this.maintenanceCharges = '',
    this.availableFrom = '',
    this.preferredTenants = '',
    this.pgSharing = '',
    this.pgGender = '',
    this.pgMeals = '',
    this.videoFile = '',
    this.videoUrl = '',
  });

  /// Id of the YouTube video of [videoUrl], null when it is not a YouTube
  /// link. Handles youtu.be/ID, watch?v=ID, shorts/ID, embed/ID and live/ID.
  String? get youtubeId => RegExp(
    r'(?:youtu\.be/|youtube\.com/(?:watch\?v=|shorts/|embed/|live/))([\w-]{11})',
  ).firstMatch(videoUrl)?.group(1);

  bool get hasVideo => videoFile.isNotEmpty || videoUrl.isNotEmpty;

  factory PropertyDetailsModel.fromJson(Map<String, dynamic> json) {
    return PropertyDetailsModel(
      id: json['id'] ?? 0,
      propertyId: json['property_id'] ?? '',
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      propertyType: json['property_type'] ?? '',
      listingType: json['listing_type'] ?? '',
      configuration: json['configuration'] ?? '',
      status: json['status'] ?? '',
      isActive: json['is_active'] ?? false,
      isFeatured: json['is_featured'] ?? false,
      isLuxury: json['is_luxury'] ?? false,
      badge: json['badge'],
      price: json['price']?.toString() ?? '0',
      pricePerSqft: json['price_per_sqft']?.toString() ?? '0',
      location: json['location'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      description: json['description'] ?? '',
      superArea: json['super_area']?.toString() ?? '0',
      bedrooms: json['bedrooms'] ?? 0,
      bathrooms: json['bathrooms'] ?? 0,
      parking: json['parking'] ?? '',
      floor: json['floor']?.toString() ?? '',
      totalFloors: json['total_floors'] ?? 0,
      facing: json['facing'] ?? '',
      furnishing: json['furnishing'] ?? '',
      ageOfProperty: json['age_of_property']?.toString(),
      ownership: json['ownership']?.toString(),
      balconies: json['balconies']?.toString() ?? '0',
      project: json['project'] ?? '',
      agentName: json['agent_name'] ?? '',
      agentType: json['agent_type'] ?? '',
      agentExperience: json['agent_experience'] ?? '',
      agentImage: json['agent_image'],
      agentPhone: json['agent_phone'] ?? '',
      agentVerified: json['agent_verified'] ?? false,
      mainImage: json['main_image'] ?? '',
      image2: json['image_2'] ?? '',
      image3: json['image_3'] ?? '',
      galleryImages:
          (json['gallery_images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      floorPlanImage: json['floor_plan_image'] ?? '',
      locationImage: json['location_image'],
      amenities: [
        if (json['amenities'] is List)
          for (final item in json['amenities'] as List)
            if ('${item ?? ''}'.trim() case final name when name.isNotEmpty)
              name,
      ],
      latitude: json['latitude']?.toString() ?? '',
      longitude: json['longitude']?.toString() ?? '',
      rapidMetroDistance: json['rapid_metro_distance']?.toString(),
      schoolDistance: json['school_distance']?.toString(),
      hospitalDistance: json['hospital_distance']?.toString(),
      isCompared: json['is_compared'] ?? false,
      creator: Creator.fromJson(json['creator'] is Map ? json['creator'] : {}),
      createdAt: json['created_at'] ?? '',
      createdBy: json['created_by'] ?? 0,
      reraNumber: _text(json['rera_number']),
      category: _text(
        json['category'] is Map ? json['category']['name'] : null,
      ),
      subCategory: _text(
        json['sub_category'] is Map ? json['sub_category']['name'] : null,
      ),
      carpetArea: _text(json['carpet_area']),
      plotArea: _text(json['plot_area']),
      securityDeposit: _text(json['security_deposit']),
      maintenanceCharges: _text(json['maintenance_charges']),
      availableFrom: _text(json['available_from']),
      preferredTenants: _text(json['preferred_tenants']),
      pgSharing: _text(json['pg_sharing']),
      pgGender: _text(json['pg_gender']),
      pgMeals: _text(json['pg_meals']),
      videoFile: _text(json['video_file']),
      videoUrl: _text(json['video_url']),
    );
  }

  static String _text(dynamic value) => value?.toString().trim() ?? '';
}

class Creator {
  final int id;
  final String name;
  final String role;
  Creator({required this.id, required this.name, required this.role});

  factory Creator.fromJson(Map json) {
    return Creator(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      role: json['role'] ?? '',
    );
  }
}
