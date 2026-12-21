class SellerDashboardModel {
  final DashboardStats stats;
  final int enquiryUnread;
  final int year;
  final List<int> years;
  final List<MonthlyStat> monthly;
  final List<PropertyTypeStat> propertyTypes;
  final List<RecentProperty> recentProperties;
  final List<RecentEnquiryModel> recentEnquiries;

  SellerDashboardModel({
    required this.stats,
    required this.enquiryUnread,
    required this.year,
    required this.years,
    required this.monthly,
    required this.propertyTypes,
    required this.recentProperties,
    required this.recentEnquiries,
  });

  factory SellerDashboardModel.fromJson(Map<String, dynamic> json) {
    return SellerDashboardModel(
      stats: DashboardStats.fromJson(_map(json['stats'])),
      enquiryUnread: _int(json['enquiry_unread']),
      year: _int(json['year']),
      years: _list(json['years']).map(_int).toList(),
      monthly: _list(
        json['monthly'],
      ).map((e) => MonthlyStat.fromJson(_map(e))).toList(),
      propertyTypes: _list(
        json['property_types'],
      ).map((e) => PropertyTypeStat.fromJson(_map(e))).toList(),
      recentProperties: _list(
        json['recent_properties'],
      ).map((e) => RecentProperty.fromJson(_map(e))).toList(),
      recentEnquiries: _list(
        json['recent_enquiries'],
      ).map((e) => RecentEnquiryModel.fromJson(e)).toList(),
    );
  }
}

class DashboardStats {
  final StatItem totalProperties;
  final StatItem activeListings;
  final StatItem totalEnquiries;
  final EventStat totalEvents;

  DashboardStats({
    required this.totalProperties,
    required this.activeListings,
    required this.totalEnquiries,
    required this.totalEvents,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalProperties: StatItem.fromJson(_map(json['total_properties'])),
      activeListings: StatItem.fromJson(_map(json['active_listings'])),
      totalEnquiries: StatItem.fromJson(_map(json['total_enquiries'])),
      totalEvents: EventStat.fromJson(_map(json['total_events'])),
    );
  }
}

class StatItem {
  final int total;
  final int thisMonth;
  final double change;

  StatItem({
    required this.total,
    required this.thisMonth,
    required this.change,
  });

  factory StatItem.fromJson(Map<String, dynamic> json) {
    return StatItem(
      total: _int(json['total']),
      thisMonth: _int(json['this_month']),
      change: _double(json['change']),
    );
  }
}

class EventStat extends StatItem {
  final int upcoming;

  EventStat({
    required super.total,
    required super.thisMonth,
    required super.change,
    required this.upcoming,
  });

  factory EventStat.fromJson(Map<String, dynamic> json) {
    return EventStat(
      total: _int(json['total']),
      thisMonth: _int(json['this_month']),
      change: _double(json['change']),
      upcoming: _int(json['upcoming']),
    );
  }
}

class MonthlyStat {
  final String month;
  final int properties;
  final int enquiries;

  MonthlyStat({
    required this.month,
    required this.properties,
    required this.enquiries,
  });

  factory MonthlyStat.fromJson(Map<String, dynamic> json) {
    return MonthlyStat(
      month: json['month']?.toString() ?? '',
      properties: _int(json['properties']),
      enquiries: _int(json['enquiries']),
    );
  }
}

class PropertyTypeStat {
  final String name;
  final int count;
  final double percentage;

  PropertyTypeStat({
    required this.name,
    required this.count,
    required this.percentage,
  });

  factory PropertyTypeStat.fromJson(Map<String, dynamic> json) {
    return PropertyTypeStat(
      name: json['name']?.toString() ?? '',
      count: _int(json['count']),
      percentage: _double(json['percentage']),
    );
  }
}

class RecentProperty {
  final int id;
  final String title;
  final String propertyType;
  final String listingType;
  final String price;
  final String location;
  final String city;
  final String mainImage;
  final bool isActive;
  final String? category;
  final String? subCategory;

  RecentProperty({
    required this.id,
    required this.title,
    required this.propertyType,
    required this.listingType,
    required this.price,
    required this.location,
    required this.city,
    required this.mainImage,
    required this.isActive,
    this.category,
    this.subCategory,
  });

  factory RecentProperty.fromJson(Map<String, dynamic> json) {
    return RecentProperty(
      id: _int(json['id']),
      title: json['title']?.toString() ?? '',
      propertyType: json['property_type']?.toString() ?? '',
      listingType: json['listing_type']?.toString() ?? '',
      price: json['price']?.toString() ?? '0',
      location: json['location']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      mainImage: json['main_image']?.toString() ?? '',
      isActive:
          json['is_active'] == true || json['is_active']?.toString() == '1',
      category: json['category']?.toString(),
      subCategory: json['sub_category']?.toString(),
    );
  }
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<dynamic> _list(dynamic value) {
  return value is List ? value : [];
}

int _int(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

class RecentEnquiryModel {
  final int id;
  final int propertyId;
  final String propertyTitle;
  final String name;
  final String email;
  final String phone;
  final bool isRead;
  final DateTime? createdAt;
  final EnquiryProperty? property;

  RecentEnquiryModel({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.name,
    required this.email,
    required this.phone,
    required this.isRead,
    this.createdAt,
    this.property,
  });

  factory RecentEnquiryModel.fromJson(Map<String, dynamic> json) {
    return RecentEnquiryModel(
      id: _int(json['id']),
      propertyId: _int(json['property_id']),
      propertyTitle: json['property_title']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      isRead: json['is_read'] == true || json['is_read']?.toString() == '1',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      property: json['property'] is Map
          ? EnquiryProperty.fromJson(_map(json['property']))
          : null,
    );
  }
}

class EnquiryProperty {
  final int id;
  final String title;
  final String? category;
  final String? subCategory;

  EnquiryProperty({
    required this.id,
    required this.title,
    this.category,
    this.subCategory,
  });

  factory EnquiryProperty.fromJson(Map<String, dynamic> json) {
    return EnquiryProperty(
      id: _int(json['id']),
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString(),
      subCategory: json['sub_category']?.toString(),
    );
  }
}
