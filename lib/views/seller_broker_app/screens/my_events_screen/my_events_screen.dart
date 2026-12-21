import 'package:bhumi_manthan/views/seller_broker_app/models/seller_event_model.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/widgets/add_property_floating.dart';
import 'package:intl/intl.dart';

import '../../../../utils/app_imports.dart';
import 'my_events_screen_controller.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  late final MyEventsScreenController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(MyEventsScreenController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: 'My Events',
        showLeading: false,
        scrollController: controller.scrollController,
      ),
      body: Obx(
        () => AppRefreshIndicator(
          onRefresh: controller.refreshEvents,
          child: controller.isLoading.value
              ? AppLoader.widget()
              : controller.errorMessage.value.isNotEmpty
              ? ApiErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.refreshEvents,
                )
              : controller.events.isEmpty
              ? NoDataAvailable()
              : ListView.builder(
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
                  itemCount:
                      controller.events.length + (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.events.length) {
                      return _paginationLoader();
                    }

                    final event = controller.events[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _eventCard(event),
                    );
                  },
                ),
        ),
      ),

      floatingActionButton: CustomFloating(text: 'Add Event'),
    );
  }

  Widget _eventCard(SellerEventModel event) {
    final statusColor = _getStatusColor(event);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        // Open event details using your named route.
        // Get.toNamed(
        //   AppRoutes.eventDetails,
        //   parameters: {'id': event.id.toString()},
        // );
      },
      child: AppContainer(
        clip: Clip.hardEdge,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event image
            Stack(
              children: [
                AppNetworkImage(
                  imgUrl: event.image,
                  height: 175,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),

                Positioned(
                  top: 12,
                  left: 12,
                  child: _badge(
                    event.eventTypeLabel.isNotEmpty
                        ? event.eventTypeLabel
                        : event.eventType,
                    AppColors.primary,
                  ),
                ),

                Positioned(
                  top: 12,
                  right: 12,
                  child: _badge(
                    event.approvalStatus.toUpperCase(),
                    _approvalColor(event.approvalStatus),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _infoRow(
                    Icons.calendar_month_outlined,
                    _formatDateRange(event.eventDate, event.endDate),
                  ),

                  const SizedBox(height: 7),

                  _infoRow(
                    Icons.access_time,
                    '${_formatTime(event.startTime)} - '
                    '${_formatTime(event.endTime)}',
                  ),

                  const SizedBox(height: 7),

                  _infoRow(
                    Icons.location_on_outlined,
                    '${event.location}, ${event.city}',
                  ),

                  const SizedBox(height: 12),

                  if (event.property != null &&
                      event.property!.title.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.home_outlined,
                            size: 17,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              event.property!.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (event.highlightLabels.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: event.highlightLabels
                          .take(3)
                          .map(
                            (label) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  const Divider(height: 24),

                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 17,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          event.organizerName.isNotEmpty
                              ? event.organizerName
                              : event.creator?.name ?? 'N/A',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Icon(
                        event.isActive ? Icons.check_circle : Icons.cancel,
                        size: 15,
                        color: event.isActive ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        event.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontSize: 11,
                          color: event.isActive ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Text(
                        'Event status:',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _eventDateStatus(event),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _paginationLoader() {
    return SizedBox(
      height: 300,
      child: Obx(() {
        if (controller.isMoreLoading.value) {
          return AppLoader.widget();
        }

        if (controller.paginationError.value.isNotEmpty) {
          return Center(
            child: TextButton(
              onPressed: () => controller.getEvents(),
              child: const Text('Retry loading more events'),
            ),
          );
        }

        return const SizedBox(height: 10);
      }),
    );
  }

  Color _approvalColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(SellerEventModel event) {
    if (!event.isActive) return Colors.red;

    final now = DateTime.now();
    final start = DateTime.tryParse(event.eventDate);
    final end = DateTime.tryParse(event.endDate);

    if (start == null || end == null) return Colors.grey;

    final today = DateTime(now.year, now.month, now.day);
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day);

    if (today.isBefore(startDate)) return Colors.blue;
    if (today.isAfter(endDate)) return Colors.grey;

    return Colors.green;
  }

  String _eventDateStatus(SellerEventModel event) {
    if (!event.isActive) return 'Inactive';

    final now = DateTime.now();
    final start = DateTime.tryParse(event.eventDate);
    final end = DateTime.tryParse(event.endDate);

    if (start == null || end == null) return 'Unknown';

    final today = DateTime(now.year, now.month, now.day);
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day);

    if (today.isBefore(startDate)) return 'Upcoming';
    if (today.isAfter(endDate)) return 'Past';

    return 'Ongoing';
  }

  String _formatDateRange(String start, String end) {
    final startDate = DateTime.tryParse(start);
    final endDate = DateTime.tryParse(end);

    if (startDate == null) return start;

    final startText = DateFormat('dd MMM yyyy').format(startDate);

    if (endDate == null || start == end) return startText;

    return '$startText - ${DateFormat('dd MMM yyyy').format(endDate)}';
  }

  String _formatTime(String time) {
    try {
      final parsed = DateFormat('HH:mm:ss').parse(time);
      return DateFormat('hh:mm a').format(parsed);
    } catch (_) {
      return time;
    }
  }
}
