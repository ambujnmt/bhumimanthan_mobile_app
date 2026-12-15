class EventOrganizerModel {
  int? id;
  String? slug;
  String? title;
  String? eventDate;
  String? endDate;
  String? startTime;
  String? endTime;
  String? location;
  String? address;
  String? city;
  String? state;
  String? mapUrl;
  int? attendees;
  OrganizerContactDetailsModel? contact;

  EventOrganizerModel({
    this.id,
    this.slug,
    this.title,
    this.eventDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.location,
    this.address,
    this.city,
    this.state,
    this.mapUrl,
    this.attendees,
    this.contact,
  });

  factory EventOrganizerModel.fromJson(Map<String, dynamic> json) {
    final event = json['event'] ?? {};

    return EventOrganizerModel(
      id: event['id'],
      slug: event['slug'],
      title: event['title'],
      eventDate: event['event_date'],
      endDate: event['end_date'],
      startTime: event['start_time'],
      endTime: event['end_time'],
      location: event['location'],
      address: event['address'],
      city: event['city'],
      state: event['state'],
      mapUrl: event['map_url'],
      attendees: json['attendees'],
      contact: json['contact'] != null
          ? OrganizerContactDetailsModel.fromJson(json['contact'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'event': {
        'id': id,
        'slug': slug,
        'title': title,
        'event_date': eventDate,
        'end_date': endDate,
        'start_time': startTime,
        'end_time': endTime,
        'location': location,
        'address': address,
        'city': city,
        'state': state,
        'map_url': mapUrl,
      },
      'attendees': attendees,
      'contact': contact?.toJson(),
    };
  }
}

class OrganizerContactDetailsModel {
  String? name;
  String? role;
  String? brand;
  String? image;
  String? city;
  String? phone;
  String? email;
  String? organizer;
  String? eventPhone;
  String? eventEmail;
  String? contactOf;

  OrganizerContactDetailsModel({
    this.name,
    this.role,
    this.brand,
    this.image,
    this.city,
    this.phone,
    this.email,
    this.organizer,
    this.eventPhone,
    this.eventEmail,
    this.contactOf,
  });

  factory OrganizerContactDetailsModel.fromJson(Map<String, dynamic> json) {
    return OrganizerContactDetailsModel(
      name: json['name'],
      role: json['role'],
      brand: json['brand'],
      image: json['image'],
      city: json['city'],
      phone: json['phone'],
      email: json['email'],
      organizer: json['organizer'],
      eventPhone: json['event_phone'],
      eventEmail: json['event_email'],
      contactOf: json['contact_of'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'role': role,
      'brand': brand,
      'image': image,
      'city': city,
      'phone': phone,
      'email': email,
      'organizer': organizer,
      'event_phone': eventPhone,
      'event_email': eventEmail,
      'contact_of': contactOf,
    };
  }
}
