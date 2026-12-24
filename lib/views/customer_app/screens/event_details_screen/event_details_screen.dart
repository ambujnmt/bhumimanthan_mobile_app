import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bhumi_manthan/views/customer_app/models/events_model.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/event_details_screen_controller.dart';

import '../../../../utils/app_imports.dart';
import 'get_organizer_number_screen/get_organizer_number_screen.dart';
import '../events_screen/widgets/events_tab.dart';
import '../property_details_screen/widgets/pds_image_widget.dart';
import 'widgets/organizer_card_widget.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final controller = Get.put(EventDetailsScreenController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'Event Details'),
      body: Obx(
        () => AppRefreshIndicator(
          onRefresh: controller.refreshData,
          child: controller.isLoading.value
              ? AppLoader.widget()
              : controller.event.value == null
              ? ApiErrorWidget()
              : _EventDetailsContent(event: controller.event.value!),
        ),
      ),
    );
  }
}

class _EventDetailsContent extends StatelessWidget {
  final EventsModel event;

  _EventDetailsContent({required this.event});

  final _con = Get.find<EventDetailsScreenController>();

  @override
  Widget build(BuildContext context) {
    final images = {
      event.image,
      ...event.images.map((e) => e.url),
    }.whereType<String>().where((e) => e.isNotEmpty).toList();
    final status = EventStatus.values.firstWhereOrNull(
      (s) => s.value == event.eventStatus,
    );
    final footfall =
        _text(event.expectedFootfallLabel) ??
        _text(event.expectedFootfall)?.replaceAll('_plus', '+');
    final builders = _text(event.buildersAttending);
    final description = _text(event.description);
    final highlights = _highlights(event);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Images on top.
          Stack(
            children: [
              images.isEmpty
                  ? _imagePlaceholder()
                  : PdsImageWidget(images: images),
              if (status != null)
                Positioned(left: 16, top: 16, child: _StatusBadge(status)),
            ],
          ),

          // Details below.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_text(event.eventTypeLabel) != null) ...[
                  _Pill(
                    icon: Icons.storefront_rounded,
                    text: event.eventTypeLabel!,
                    color: AppColors.primary,
                  ),
                  heightSpace10,
                ],
                CustomText.kText(
                  event.title ?? '',
                  size: 24,
                  lines: 3,
                  weight: FontWeight.w700,
                  family: CustomFonts.outfit,
                  color: black,
                ),
                if (_hostedBy(event) case final host?) ...[
                  heightSpace8,
                  Row(
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: AppColors.primarylight,
                      ),
                      widthSpace5,
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'Hosted by ',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.subtitle,
                            ),
                            children: [
                              TextSpan(
                                text: host,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: black,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                _EventScheduleCard(event: event),
                heightSpace15,
                _VenueCard(event: event),
                if (footfall != null || builders != null) ...[
                  heightSpace15,
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (footfall != null)
                          Expanded(
                            child: _StatTile(
                              icon: Icons.groups_rounded,
                              label: 'Expected Footfall',
                              value: footfall,
                              color: AppColors.primary,
                            ),
                          ),
                        if (footfall != null && builders != null) widthSpace12,
                        if (builders != null)
                          Expanded(
                            child: _StatTile(
                              icon: Icons.apartment_rounded,
                              label: 'Builders Attending',
                              value: builders,
                              color: black,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Obx(
                  () => _con.eventOrganizer.value == null
                      ? CustomButton(
                          text: 'Get Organizer Number',
                          leftIcon: Icons.call_rounded,
                          radiusVal: 14,
                          onTap: () => Get.to(
                            () => GetOrganizerNumberScreen(
                              eventId: event.id.toString(),
                            ),
                          ),
                        )
                      : OrganizerCard(data: _con.eventOrganizer.value!),
                ),
                if (description != null) ...[
                  _SectionTitle('About Event'),
                  _Card(
                    child: CustomText.kText(
                      description,
                      size: 14,
                      lines: null,
                      color: Colors.grey.shade800,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.55,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ],
                if (highlights.isNotEmpty) ...[
                  _SectionTitle('Event Highlights'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (icon, label) in highlights)
                        _HighlightChip(icon: icon, label: label),
                    ],
                  ),
                ],
                if (_text(event.brochure) case final brochure?) ...[
                  _SectionTitle('Brochure'),
                  _BrochureCard(url: brochure),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.secondary, AppColors.primarylight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        Icons.event_available_rounded,
        size: 64,
        color: white.withValues(alpha: .8),
      ),
    );
  }
}

/// The text, or null when it is missing or blank.
String? _text(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}

/// "Organizer · Brand", without repeats or blanks.
String? _hostedBy(EventsModel event) {
  final names = {
    _text(event.organizerName),
    _text(event.brandName),
  }.whereType<String>();
  return names.isEmpty ? null : names.join(' · ');
}

const _highlightIcons = {
  'new_project_launch': Icons.rocket_launch_rounded,
  'pre_launch': Icons.new_releases_rounded,
  'channel_partner_meet': Icons.handshake_rounded,
  'special_offers': Icons.local_offer_rounded,
  'food_beverages': Icons.restaurant_rounded,
  'free_entry': Icons.confirmation_number_rounded,
  'home_loan': Icons.account_balance_rounded,
  'site_visit': Icons.directions_bus_rounded,
  'spot_booking': Icons.task_alt_rounded,
};

/// Icon and label of each highlight, with the "other" text at the end.
List<(IconData, String)> _highlights(EventsModel event) {
  final keys = event.highlights;
  final labels = event.highlightLabels;
  final list = <(IconData, String)>[
    for (var i = 0; i < (labels.isNotEmpty ? labels.length : keys.length); i++)
      (
        _highlightIcons[i < keys.length ? keys[i] : ''] ??
            Icons.check_circle_rounded,
        labels.isNotEmpty ? labels[i] : firstCap(keys[i].replaceAll('_', ' ')),
      ),
  ];
  final other = _text(event.highlightOther);
  if (other != null) list.add((Icons.auto_awesome_rounded, other));
  return list;
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          widthSpace8,
          CustomText.kText(
            text,
            size: 18,
            weight: FontWeight.w700,
            family: CustomFonts.outfit,
            color: black,
          ),
        ],
      ),
    );
  }
}

/// White rounded card with a soft shadow, used by every section.
class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: grey.shade200),
        boxShadow: [
          BoxShadow(
            color: black.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Pill({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          widthSpace5,
          CustomText.kText(
            text,
            size: 12,
            lines: 1,
            weight: FontWeight.w700,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final EventStatus status;
  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: status.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: black.withValues(alpha: .2), blurRadius: 8),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 8, color: white),
          widthSpace5,
          CustomText.kText(
            status.label,
            size: 12,
            lines: 1,
            weight: FontWeight.w700,
            color: white,
          ),
        ],
      ),
    );
  }
}

/// Venue name and address, with a button for directions.
class _VenueCard extends StatelessWidget {
  final EventsModel event;
  const _VenueCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final venue = _text(event.location);
    final address = [
      _text(event.address)?.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ', '),
      _text(event.city),
      _text(event.state),
    ].whereType<String>().join(', ');
    final directions = _directionsUrl(event);
    if (venue == null && address.isEmpty) return const SizedBox.shrink();

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 22,
                  color: Colors.red.shade600,
                ),
              ),
              widthSpace12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText.kText(
                      'VENUE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.subtitle,
                      ),
                    ),
                    heightSpace3,
                    CustomText.kText(
                      venue ?? event.city ?? '',
                      size: 16,
                      weight: FontWeight.w700,
                      color: black,
                    ),
                    if (address.isNotEmpty) ...[
                      heightSpace3,
                      CustomText.kText(
                        address,
                        size: 13,
                        lines: 3,
                        color: AppColors.subtitle,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (directions != null) ...[
            heightSpace12,
            OutlinedButton.icon(
              onPressed: () => _openUrl(directions, 'Unable to open maps.'),
              icon: const Icon(Icons.directions_rounded, size: 18),
              label: const Text('Get Directions'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondary,
                side: BorderSide(
                  color: AppColors.secondary.withValues(alpha: .3),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Directions to the event from its coordinates, else its map link.
Uri? _directionsUrl(EventsModel event) {
  final lat = double.tryParse(event.latitude ?? '');
  final lng = double.tryParse(event.longitude ?? '');
  if (lat != null && lng != null && (lat != 0 || lng != 0)) {
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$lat,$lng',
    });
  }
  final link = _text(event.mapUrl);
  return link == null ? null : Uri.tryParse(link);
}

Future<void> _openUrl(Uri url, String error) async {
  try {
    if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
  } catch (e) {
    debugPrint('Error opening $url: $e');
  }
  AppToast.error(error);
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          heightSpace10,
          CustomText.kText(
            value,
            size: 16,
            weight: FontWeight.w800,
            family: CustomFonts.outfit,
            color: black,
          ),
          heightSpace3,
          CustomText.kText(label, size: 12, color: AppColors.subtitle),
        ],
      ),
    );
  }
}

class _HighlightChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HighlightChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.green.shade600),
          const SizedBox(width: 6),
          Flexible(
            child: CustomText.kText(
              label,
              size: 13,
              weight: FontWeight.w600,
              color: black,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrochureCard extends StatelessWidget {
  final String url;
  const _BrochureCard({required this.url});

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url);
    final isPdf = url.toLowerCase().split('?').first.endsWith('.pdf');

    return _Card(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPdf ? Icons.picture_as_pdf_rounded : Icons.description_rounded,
              color: AppColors.primary,
            ),
          ),
          widthSpace12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText.kText(
                  'Event Brochure',
                  size: 15,
                  weight: FontWeight.w700,
                  color: black,
                ),
                CustomText.kText(
                  'Tap View to open it',
                  size: 12,
                  color: AppColors.subtitle,
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: uri == null
                ? null
                : () => _openUrl(uri, 'Unable to open the brochure.'),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('View'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Start and end of the event, each with its date and time, and how many
/// days it runs.
class _EventScheduleCard extends StatelessWidget {
  final EventsModel event;

  const _EventScheduleCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final start = DateTime.tryParse(event.eventDate ?? '');
    final end = DateTime.tryParse(event.endDate ?? '') ?? start;
    final days = start == null || end == null
        ? null
        : DateUtils.dateOnly(end).difference(DateUtils.dateOnly(start)).inDays +
              1;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: grey.shade200),
        boxShadow: [
          BoxShadow(
            color: black.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.event_note_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              widthSpace10,
              Expanded(
                child: CustomText.kText(
                  'Event Schedule',
                  size: 16,
                  weight: FontWeight.w700,
                  family: CustomFonts.outfit,
                  color: black,
                ),
              ),
              if (days != null && days > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: CustomText.kText(
                    days == 1 ? '1 Day' : '$days Days',
                    size: 12,
                    weight: FontWeight.w700,
                    color: AppColors.secondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ScheduleBlock(
                    label: 'STARTS',
                    date: start,
                    rawDate: event.eventDate,
                    time: event.startTime,
                    color: AppColors.secondary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: white,
                        shape: BoxShape.circle,
                        border: Border.all(color: grey.shade300),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.subtitle,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _ScheduleBlock(
                    label: 'ENDS',
                    date: end,
                    rawDate: event.endDate ?? event.eventDate,
                    time: event.endTime,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleBlock extends StatelessWidget {
  final String label;
  final DateTime? date;
  final String? rawDate;
  final String? time;
  final Color color;

  const _ScheduleBlock({
    required this.label,
    required this.date,
    required this.rawDate,
    required this.time,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final date = this.date;
    final time = this.time;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText.kText(
            label,
            size: 11,
            weight: FontWeight.w800,
            color: color,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 1.2,
            ),
          ),
          heightSpace5,
          if (date == null)
            CustomText.kText(rawDate ?? '-', size: 15, weight: FontWeight.w700)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CustomText.kText(
                  '${date.day}',
                  size: 30,
                  lines: 1,
                  weight: FontWeight.w800,
                  family: CustomFonts.outfit,
                  color: AppColors.secondary,
                ),
                widthSpace8,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText.kText(
                        DateFormat('MMM yyyy').format(date),
                        size: 13,
                        lines: 1,
                        weight: FontWeight.w700,
                        color: black,
                      ),
                      CustomText.kText(
                        DateFormat('EEEE').format(date),
                        size: 12,
                        lines: 1,
                        color: AppColors.subtitle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (time != null && time.isNotEmpty) ...[
            heightSpace8,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time_rounded, size: 14, color: color),
                  const SizedBox(width: 4),
                  Flexible(
                    child: CustomText.kText(
                      _formatTime(time),
                      size: 12,
                      lines: 1,
                      weight: FontWeight.w700,
                      color: black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _formatTime(String time) {
  final parts = time.split(':');

  if (parts.length < 2) return time;

  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);

  if (hour == null || minute == null) return time;

  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;

  return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
}
