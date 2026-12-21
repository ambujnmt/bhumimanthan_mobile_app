import 'package:intl/intl.dart';

import '../../../../utils/app_imports.dart';
import '../../helpers/seller_listing.dart';
import '../../widgets/details_widgets.dart';
import '../../widgets/form_widgets.dart';
import 'seller_details_screen.dart';

class SellerEventDetails extends StatelessWidget {
  const SellerEventDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return SellerDetailsScreen(
      type: SellerListing.event,
      images: (data) => [
        if (data['images'] case final List images when images.isNotEmpty)
          for (final image in images.whereType<Map>()) detailText(image, 'url')
        else
          detailText(data, 'image'),
      ].where((e) => e.isNotEmpty).toList(),
      title: (data) => detailText(data, 'title'),
      location: (data) => [
        'location',
        'city',
        'state',
      ].map((e) => detailText(data, e)).where((e) => e.isNotEmpty).join(', '),
      highlight: _dates,
      statusChips: (data) {
        final (label, color) = _progress(data);
        return [
          if (label.isNotEmpty) detailsChip(label, color, icon: Icons.schedule),
        ];
      },
      isOver: (data) => _progress(data).$1 == _completed,
      sections: _sections,
    );
  }

  static const _completed = 'Completed';

  String _endDate(Map data) => detailText(data, 'end_date').isEmpty
      ? detailText(data, 'event_date')
      : detailText(data, 'end_date');

  String _dates(Map data) {
    final start = detailDate(detailText(data, 'event_date'));
    final end = detailDate(_endDate(data));
    return start == end ? start : '$start - $end';
  }

  (String, Color) _progress(Map data) {
    final start = DateTime.tryParse(detailText(data, 'event_date'));
    final end = DateTime.tryParse(_endDate(data));
    if (start == null || end == null) return ('', grey);
    final now = DateTime.now();
    // UTC days, so that no day is longer or shorter than 24 hours.
    DateTime day(DateTime e) => DateTime.utc(e.year, e.month, e.day);
    final days = day(start).difference(day(now)).inDays;
    if (days == 1) return ('Starts tomorrow', Colors.blue.shade700);
    if (days > 1) return ('Starts in $days days', Colors.blue.shade700);
    if (day(now).isAfter(day(end))) return (_completed, grey.shade700);
    return ('Ongoing', green);
  }

  String _time(String value) {
    final time = DateTime.tryParse('2000-01-01 $value');
    return time == null ? value : DateFormat('h:mm a').format(time);
  }

  List<Widget> _sections(Map data) {
    final description = detailText(data, 'description');
    final highlights = [
      if (data['highlight_labels'] case final List labels)
        ...labels.map((e) => '$e'),
      detailText(data, 'highlight_other'),
    ].where((e) => e.isNotEmpty).toSet();
    final property = data['property'];

    return [
      detailsCard('Event Details', [
        ('Event Type', detailText(data, 'event_type_label')),
        ('Date', _dates(data)),
        (
          'Time',
          [
            'start_time',
            'end_time',
          ].map((e) => _time(detailText(data, e))).join(' - '),
        ),
        ('Organizer', detailText(data, 'organizer_name')),
        ('Project / Brand', detailText(data, 'brand_name')),
        ('Contact Phone', detailText(data, 'contact_phone')),
        ('Contact Email', detailText(data, 'contact_email')),
        ('Expected Footfall', detailText(data, 'expected_footfall_label')),
        ('Builders Attending', detailText(data, 'builders_attending')),
      ]),
      if (highlights.isNotEmpty)
        formCard('Key Highlights', [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final text in highlights)
                detailsChip(text, AppColors.primary),
            ],
          ),
        ]),
      detailsCard('Venue', [
        ('Venue Name', detailText(data, 'location')),
        ('Address', detailText(data, 'address')),
        ('City', detailText(data, 'city')),
        ('State', detailText(data, 'state')),
      ]),
      detailsCard('Shown On', [
        (
          'Website pages',
          property is Map
              ? 'Events page and "${detailText(property, 'title')}"'
              : data['agent_id'] != null
              ? 'Events page and all your properties'
              : 'Events page only',
        ),
      ]),
      if (description.isNotEmpty)
        formCard('Description', [
          CustomText.kText(description, size: 14, lines: null),
        ]),
      detailsLinks('Links', [
        (
          Icons.map_outlined,
          'Open in Google Maps',
          detailText(data, 'map_url'),
        ),
        (
          Icons.picture_as_pdf_outlined,
          'View brochure',
          detailText(data, 'brochure'),
        ),
      ]),
    ];
  }
}
