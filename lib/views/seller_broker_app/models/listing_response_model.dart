/// Someone's response to a listing: an enquiry, an event registration or a
/// site visit booking.
class ListingResponse {
  final String name;
  final String phone;
  final String email;
  final String message;
  final DateTime? createdAt;
  final bool isRead;

  /// People coming, for event registrations.
  final int attendees;

  /// Slot and status, for site visit bookings.
  final String timeLabel;
  final String status;

  const ListingResponse({
    required this.name,
    required this.phone,
    required this.email,
    required this.message,
    required this.createdAt,
    required this.isRead,
    required this.attendees,
    required this.timeLabel,
    required this.status,
  });

  factory ListingResponse.fromJson(Map json) {
    String valueOf(String name) => json[name]?.toString().trim() ?? '';
    return ListingResponse(
      name: valueOf('name'),
      phone: valueOf('phone'),
      email: valueOf('email'),
      message: valueOf('message'),
      createdAt: DateTime.tryParse(valueOf('created_at'))?.toLocal(),
      // Only a clear "unread" counts as new.
      isRead: json['is_read'] != false && json['is_read'] != 0,
      attendees: int.tryParse(valueOf('attendees')) ?? 1,
      timeLabel: valueOf('time_label'),
      status: valueOf('status'),
    );
  }
}
