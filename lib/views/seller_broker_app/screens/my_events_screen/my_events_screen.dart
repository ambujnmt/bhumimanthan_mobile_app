import 'package:bhumi_manthan/views/seller_broker_app/models/seller_event_model.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/widgets/add_property_floating.dart';
import 'package:intl/intl.dart';

import '../../../../utils/app_imports.dart';
import '../../helpers/seller_listing.dart';
import '../../widgets/seller_listing_card.dart';
import 'my_events_screen_controller.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final MyEventsScreenController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(MyEventsScreenController());
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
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
              : ListView.separated(
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppDimentions.defaultScreenPadding,
                    AppDimentions.defaultScreenPadding,
                    AppDimentions.defaultScreenPadding,
                    120,
                  ),
                  itemCount:
                      controller.events.length + (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.events.length) {
                      return _paginationLoader();
                    }

                    final event = controller.events[index];

                    return _eventCard(event);
                  },
                  separatorBuilder: (context, index) => heightSpace12,
                ),
        ),
      ),

      floatingActionButton: CustomFloating(
        text: 'Add Event',
        onTap: () => Get.toNamed(SellerRoutes.addEventScreen),
      ),
    );
  }

  Widget _eventCard(SellerEventModel event) {
    final organizer = event.organizerName.isNotEmpty
        ? event.organizerName
        : event.creator?.name ?? 'N/A';

    return SellerListingCard(
      image: event.image,
      badge: event.eventTypeLabel.isNotEmpty
          ? event.eventTypeLabel
          : event.eventType,
      title: event.title,
      location: [
        event.location,
        event.city,
      ].where((e) => e.isNotEmpty).join(', '),
      details:
          '${_formatTime(event.startTime)} - ${_formatTime(event.endTime)}',
      price: _formatDateRange(event.eventDate, event.endDate),
      footerIcon: Icons.person_outline,
      footer: '${_eventDateStatus(event)} • $organizer',
      approvalStatus: event.approvalStatus,
      note: event.approvalNote,
      onTap: () => SellerListing.event.openDetails(event.id),
      onEdit: () => SellerListing.event.openEdit(event.id),
      onDelete: () => SellerListing.event.delete(event.id, event.title),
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
