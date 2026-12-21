class SellerEventModel {
  final int id;
  final String title;
  final String slug;
  final String eventType;
  final String eventTypeLabel;
  final String organizerName;
  final String brandName;
  final String description;
  final String eventDate;
  final String endDate;
  final String startTime;
  final String endTime;
  final String location;
  final String address;
  final String city;
  final String state;
  final String? image;
  final bool isActive;
  final String approvalStatus;
  final String? approvalNote;
  final String? expectedFootfallLabel;
  final List<String> highlights;
  final List<String> highlightLabels;
  final EventProperty? property;
  final EventCreator? creator;

  SellerEventModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.eventType,
    required this.eventTypeLabel,
    required this.organizerName,
    required this.brandName,
    required this.description,
    required this.eventDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.address,
    required this.city,
    required this.state,
    required this.isActive,
    required this.approvalStatus,
    required this.highlights,
    required this.highlightLabels,
    this.image,
    this.approvalNote,
    this.expectedFootfallLabel,
    this.property,
    this.creator,
  });

  factory SellerEventModel.fromJson(Map<String, dynamic> json) {
    return SellerEventModel(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      eventType: json['event_type']?.toString() ?? '',
      eventTypeLabel: json['event_type_label']?.toString() ?? '',
      organizerName: json['organizer_name']?.toString() ?? '',
      brandName: json['brand_name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      eventDate: json['event_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      image: json['image']?.toString(),
      isActive:
          json['is_active'] == true || json['is_active']?.toString() == '1',
      approvalStatus: json['approval_status']?.toString() ?? '',
      approvalNote: json['approval_note']?.toString(),
      expectedFootfallLabel: json['expected_footfall_label']?.toString(),
      highlights: _toStringList(json['highlights']),
      highlightLabels: _toStringList(json['highlight_labels']),
      property: json['property'] is Map
          ? EventProperty.fromJson(_toMap(json['property']))
          : null,
      creator: json['creator'] is Map
          ? EventCreator.fromJson(_toMap(json['creator']))
          : null,
    );
  }
}

class EventProperty {
  final int id;
  final String title;
  final String propertyId;
  final String city;

  EventProperty({
    required this.id,
    required this.title,
    required this.propertyId,
    required this.city,
  });

  factory EventProperty.fromJson(Map<String, dynamic> json) {
    return EventProperty(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
    );
  }
}

class EventCreator {
  final int id;
  final String name;
  final String email;
  final String role;

  EventCreator({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory EventCreator.fromJson(Map<String, dynamic> json) {
    return EventCreator(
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

class EventPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  EventPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory EventPagination.fromJson(Map<String, dynamic> json) {
    return EventPagination(
      currentPage: _toInt(json['current_page']),
      lastPage: _toInt(json['last_page']),
      perPage: _toInt(json['per_page']),
      total: _toInt(json['total']),
    );
  }
}
