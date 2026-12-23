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
                separatorBuilder: (context, index) => heightSpace10,
              ),
      ),
    );
  }
}

Widget _eventCard(EventsModel event, EventStatus status) {
  return InkWell(
    onTap: () =>
        Get.toNamed(AppRoutes.eventDetailsScreen, arguments: {'id': event.id}),
    child: AppContainer(
      clip: Clip.antiAlias,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AppNetworkImage(
                height: 160,
                width: double.infinity,
                imgUrl: event.image,
                fit: BoxFit.cover,
              ),
              Positioned(top: 10, left: 10, child: _statusTag(status)),
            ],
          ),

          Padding(
            padding: EdgeInsets.all(AppDimentions.screenPaddingS),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText.kText(
                  event.title ?? '',
                  size: 17,
                  weight: FontWeight.w700,
                  lines: 2,
                ),
                const SizedBox(height: 7),

                CustomText.kText(
                  event.description ?? '',
                  size: 13,
                  color: Colors.grey.shade600,
                ),

                const SizedBox(height: 10),

                _eventInfo(Icons.location_on_outlined, event.location ?? ''),
                const SizedBox(height: 9),
                _eventInfo(
                  Icons.calendar_month_outlined,
                  '${formatDate(DateTime.parse(event.eventDate!))} - ${formatDate(DateTime.parse(event.endDate!))}',
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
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
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: Colors.grey.shade600),
      const SizedBox(width: 9),
      Expanded(
        child: CustomText.kText(
          value,
          size: 13,
          weight: FontWeight.w600,
          color: Colors.grey.shade600,
        ),
      ),
    ],
  );
}
