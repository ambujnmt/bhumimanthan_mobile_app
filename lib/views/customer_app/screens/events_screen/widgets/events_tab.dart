import 'package:intl/intl.dart';

import '../../../models/events_model.dart';
import '../../../../../utils/app_imports.dart';

enum EventStatus {
  live(label: 'Live Now', value: 'live', color: Color(0xFFD92D20)),
  upcoming(label: 'Upcoming', value: 'upcoming', color: Color(0xFF1E8557)),
  past(label: 'Ended', value: 'past', color: Color(0xFF5F6673));

  const EventStatus({
    required this.label,
    required this.value,
    required this.color,
  });

  /// Text and colour of the tag on the event card.
  final String label;
  final Color color;

  /// Name of the status in the API.
  final String value;
}

class EventsTab extends StatefulWidget {
  final EventStatus status;
  const EventsTab({super.key, required this.status});

  @override
  State<EventsTab> createState() => _EventsTabState();
}

class _EventsTabState extends State<EventsTab>
    with AutomaticKeepAliveClientMixin {
  final _api = ApiServices();

  final isLoading = true.obs;

  final events = Rxn<List<EventsModel>>();

  Future<void> _getData() async {
    final res = await _api.get(
      '/events',
      queries: {'status': widget.status.value},
      // skipLocation: true,
    );
    if (!res.success) return;
    events.value = JsonParser.parseList(
      res.data['data']['events'],
      (j) => EventsModel.fromJson(j),
    );
  }

  Future<void> refreshData() async {
    isLoading(true);
    await _getData();
    isLoading(false);
  }

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Obx(
      () => AppRefreshIndicator(
        onRefresh: refreshData,
        child: isLoading.value
            ? AppLoader.widget()
            : events.value == null
            ? ApiErrorWidget(onRetry: refreshData)
            : events.value!.isEmpty
            ? NoDataAvailable()
            : ListView.separated(
                itemCount: events.value!.length,
                padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
                itemBuilder: (context, index) {
                  final event = events.value![index];
                  return _eventCard(
                    event,
                    EventStatus.values.firstWhereOrNull(
                          (s) => s.value == event.eventStatus,
                        ) ??
                        widget.status,
                  );
                },
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
              ),
      ),
    );
  }
}

Widget _eventCard(EventsModel event, EventStatus status) {
  final start = DateTime.tryParse(event.eventDate ?? '');
  final end = DateTime.tryParse(event.endDate ?? '');
  final place = {
    _clean(event.location),
    _clean(event.city),
  }.whereType<String>().join(', ');
  final host = {
    _clean(event.organizerName),
    _clean(event.brandName),
  }.whereType<String>().join(' · ');
  final time = [
    _clean(event.startTime),
    _clean(event.endTime),
  ].whereType<String>().map(_time).join(' - ');
  final footfall =
      _clean(event.expectedFootfallLabel) ??
      _clean(event.expectedFootfall)?.replaceAll('_plus', '+');

  return Container(
    decoration: BoxDecoration(
      color: white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: grey.shade200),
      boxShadow: [
        BoxShadow(
          color: black.withValues(alpha: .06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed(
          AppRoutes.eventDetailsScreen,
          arguments: {'id': event.id},
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 175,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(imgUrl: event.image, fit: BoxFit.cover),
                  // Darkens the bottom, so the date badge stands out.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [.45, 1],
                        colors: [
                          Colors.transparent,
                          black.withValues(alpha: .55),
                        ],
                      ),
                    ),
                  ),
                  Positioned(top: 12, left: 12, child: _statusTag(status)),
                  if (_clean(event.eventTypeLabel) case final type?)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: white.withValues(alpha: .92),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: CustomText.kText(
                          type,
                          size: 11,
                          lines: 1,
                          weight: FontWeight.w700,
                          color: black,
                        ),
                      ),
                    ),
                  if (start != null)
                    Positioned(left: 12, bottom: 12, child: _dateBadge(start)),
                  if (footfall != null)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.groups_rounded,
                            size: 16,
                            color: white,
                          ),
                          const SizedBox(width: 4),
                          CustomText.kText(
                            footfall,
                            size: 12,
                            lines: 1,
                            weight: FontWeight.w700,
                            color: white,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.kText(
                    event.title ?? '',
                    size: 17,
                    lines: 2,
                    weight: FontWeight.w700,
                    family: CustomFonts.outfit,
                    color: black,
                  ),
                  if (host.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    CustomText.kText(
                      'by $host',
                      size: 12,
                      lines: 1,
                      color: AppColors.subtitle,
                    ),
                  ],
                  const SizedBox(height: 10),
                  if (place.isNotEmpty) ...[
                    _eventInfo(Icons.location_on_outlined, place),
                    const SizedBox(height: 6),
                  ],
                  if (start != null)
                    _eventInfo(
                      Icons.calendar_today_outlined,
                      [
                        _dateRange(start, end),
                        if (time.isNotEmpty) time,
                      ].join('  •  '),
                    ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: grey.shade200),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: CustomText.kText(
                          _statusNote(status, start),
                          size: 12,
                          lines: 1,
                          color: AppColors.subtitle,
                        ),
                      ),
                      CustomText.kText(
                        'View Details',
                        size: 13,
                        lines: 1,
                        weight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Day and month of the start, like a small calendar page.
Widget _dateBadge(DateTime date) {
  return Container(
    width: 50,
    padding: const EdgeInsets.symmetric(vertical: 5),
    decoration: BoxDecoration(
      color: white,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomText.kText(
          DateFormat('MMM').format(date).toUpperCase(),
          size: 10,
          lines: 1,
          weight: FontWeight.w800,
          color: AppColors.primary,
        ),
        CustomText.kText(
          '${date.day}',
          size: 20,
          lines: 1,
          weight: FontWeight.w800,
          family: CustomFonts.outfit,
          color: black,
        ),
      ],
    ),
  );
}

/// "23 Dec - 31 Dec 2026", or one date when it ends the same day.
String _dateRange(DateTime start, DateTime? end) {
  if (end == null || DateUtils.isSameDay(start, end)) {
    return DateFormat('d MMM yyyy').format(start);
  }
  final from = DateFormat(
    start.year == end.year ? 'd MMM' : 'd MMM yyyy',
  ).format(start);
  return '$from - ${DateFormat('d MMM yyyy').format(end)}';
}

/// "19:46:00" becomes "7:46 PM".
String _time(String value) {
  final parts = value.split(':');
  final hour = int.tryParse(parts.first);
  final minute = parts.length > 1 ? int.tryParse(parts[1]) : 0;
  if (hour == null || minute == null) return value;
  return DateFormat('h:mm a').format(DateTime(2000, 1, 1, hour, minute));
}

/// "Happening now", "Starts in 5 days" or "This event has ended".
String _statusNote(EventStatus status, DateTime? start) {
  switch (status) {
    case EventStatus.live:
      return 'Happening now';
    case EventStatus.past:
      return 'This event has ended';
    case EventStatus.upcoming:
      if (start == null) return 'Coming soon';
      final days = DateUtils.dateOnly(
        start,
      ).difference(DateUtils.dateOnly(DateTime.now())).inDays;
      if (days <= 0) return 'Starts today';
      if (days == 1) return 'Starts tomorrow';
      return 'Starts in $days days';
  }
}

String? _clean(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}

Widget _statusTag(EventStatus status) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: status.color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status == EventStatus.live) ...[
          const Icon(Icons.circle, size: 7, color: white),
          const SizedBox(width: 5),
        ],
        CustomText.kText(
          status.label,
          size: 12,
          weight: FontWeight.w700,
          color: white,
        ),
      ],
    ),
  );
}

Widget _eventInfo(IconData icon, String value) {
  return Row(
    children: [
      Icon(icon, size: 16, color: AppColors.primary),
      const SizedBox(width: 8),
      Expanded(
        child: CustomText.kText(
          value,
          size: 13,
          lines: 1,
          weight: FontWeight.w600,
          color: Colors.grey.shade800,
        ),
      ),
    ],
  );
}
