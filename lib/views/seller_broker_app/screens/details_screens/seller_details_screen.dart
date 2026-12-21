import '../../../../utils/app_imports.dart';
import '../../helpers/seller_listing.dart';
import '../../models/listing_response_model.dart';
import '../../widgets/details_widgets.dart';
import '../../widgets/form_widgets.dart';
import 'seller_details_controller.dart';

/// Frame of the property, project and event details: pictures, title, status,
/// performance, then the [sections] of that listing.
class SellerDetailsScreen extends StatefulWidget {
  final SellerListing type;
  final List<String> Function(Map data) images;
  final String Function(Map data) title;
  final String Function(Map data) location;

  /// The highlighted line, such as the price.
  final String Function(Map data) highlight;
  final List<Widget> Function(Map data) statusChips;
  final bool Function(Map data)? isOver;
  final List<Widget> Function(Map data) sections;

  const SellerDetailsScreen({
    super.key,
    required this.type,
    required this.images,
    required this.title,
    required this.location,
    required this.highlight,
    required this.statusChips,
    this.isOver,
    required this.sections,
  });

  @override
  State<SellerDetailsScreen> createState() => _SellerDetailsScreenState();
}

class _SellerDetailsScreenState extends State<SellerDetailsScreen> {
  late final _con = Get.put(
    SellerDetailsController(widget.type),
    tag: widget.type.name,
  );
  final _scrollController = ScrollController();

  bool get _isEvent => widget.type == SellerListing.event;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _delete(Map data) async {
    final isDeleted = await widget.type.delete(_con.id, widget.title(data));
    // Get.back() would only close the open toast.
    if (isDeleted && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final data = _con.data.value;
      return Scaffold(
        appBar: CustomAppbar(
          title: '${widget.type.label} Details',
          scrollController: _scrollController,
        ),
        body: _con.isLoading.value && data == null
            ? AppLoader.widget()
            : data == null
            ? ApiErrorWidget(
                message: 'Unable to load the ${widget.type.name} details.',
                onRetry: _con.load,
              )
            : AppRefreshIndicator(
                onRefresh: _con.refreshData,
                child: _content(data),
              ),
        bottomNavigationBar: data == null ? null : _bottomBar(data),
      );
    });
  }

  Widget _content(Map data) {
    final location = widget.location(data);
    final highlight = widget.highlight(data);
    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
      children: [
        DetailsGallery(images: widget.images(data)),
        heightSpace14,
        CustomText.kText(
          widget.title(data),
          size: 19,
          lines: 4,
          weight: FontWeight.w700,
        ),
        if (location.isNotEmpty) ...[
          heightSpace4,
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 17, color: grey),
              widthSpace4,
              Expanded(
                child: CustomText.kText(location, size: 13, color: grey),
              ),
            ],
          ),
        ],
        if (highlight.isNotEmpty) ...[
          heightSpace6,
          CustomText.kText(
            highlight,
            size: 18,
            weight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ],
        heightSpace16,
        DetailsStatusCard(
          data: data,
          name: widget.type.name,
          chips: widget.statusChips(data),
          isOver: widget.isOver?.call(data) ?? false,
        ),
        Obx(_performance),
        ...widget.sections(data),
      ],
    );
  }

  // ------------------------------------------------------------ performance

  Widget _performance() {
    if (_con.isPerformanceLoading.value) {
      return formCard('Performance', [
        SizedBox(height: 90, child: AppLoader.widget(size: 28)),
      ]);
    }
    if (_con.hasPerformanceError.value) {
      return formCard('Performance', [
        CustomText.kText('Unable to load the enquiries.', size: 13),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _con.loadPerformance,
            child: const Text('Try again'),
          ),
        ),
      ]);
    }

    final responses = _con.responses;
    final since = DateTime.now().subtract(const Duration(days: 30));
    final recent = responses.where((e) => e.createdAt?.isAfter(since) ?? false);
    final stats = <(String, int, IconData, Color)>[
      (
        _isEvent ? 'Registrations' : 'Enquiries',
        responses.length,
        Icons.question_answer_outlined,
        AppColors.primary,
      ),
      if (_isEvent)
        (
          'Total attendees',
          responses.fold(0, (sum, e) => sum + e.attendees),
          Icons.groups_outlined,
          Colors.teal,
        )
      else
        (
          'Unread',
          responses.where((e) => !e.isRead).length,
          Icons.mark_email_unread_outlined,
          red,
        ),
      ('Last 30 days', recent.length, Icons.trending_up, AppColors.secondary),
      if (widget.type == SellerListing.property)
        (
          'Visit bookings',
          _con.bookings.length,
          Icons.event_available_outlined,
          Colors.teal,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        formCard('Performance', [
          LayoutBuilder(
            builder: (_, constraints) => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (label, value, icon, color) in stats)
                  SizedBox(
                    width: (constraints.maxWidth - 10) / 2,
                    child: _statTile(label, value, icon, color),
                  ),
              ],
            ),
          ),
        ]),
        _ResponsesCard(
          title: _isEvent ? 'Registrations' : 'Enquiries',
          emptyText: _isEvent ? 'No registrations yet.' : 'No enquiries yet.',
          items: responses,
          showAttendees: _isEvent,
        ),
        if (_con.bookings.isNotEmpty)
          _ResponsesCard(title: 'Visit Bookings', items: _con.bookings),
      ],
    );
  }

  Widget _statTile(String label, int value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          widthSpace10,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText.kText('$value', size: 20, weight: FontWeight.w700),
                CustomText.kText(label, size: 12, lines: 1, color: grey),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(Map data) {
    return CustomBottomNavContainer(
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'Delete',
              textSize: 15,
              color: white,
              textColor: red,
              border: Border.all(color: red.withValues(alpha: .4)),
              onTap: () => _delete(data),
            ),
          ),
          widthSpace12,
          Expanded(
            flex: 2,
            child: CustomButton(
              text: 'Edit ${widget.type.label}',
              onTap: _con.edit,
            ),
          ),
        ],
      ),
    );
  }
}

/// People who responded, the latest five until "Show all" is tapped.
class _ResponsesCard extends StatefulWidget {
  final String title;
  final String emptyText;
  final List<ListingResponse> items;
  final bool showAttendees;

  const _ResponsesCard({
    required this.title,
    this.emptyText = '',
    required this.items,
    this.showAttendees = false,
  });

  @override
  State<_ResponsesCard> createState() => _ResponsesCardState();
}

class _ResponsesCardState extends State<_ResponsesCard> {
  static const _previewCount = 5;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final shown = _showAll ? items : items.take(_previewCount).toList();
    return formCard(widget.title, [
      if (items.isEmpty)
        CustomText.kText(widget.emptyText, size: 13, color: grey),
      for (final (i, item) in shown.indexed) ...[
        if (i > 0) Divider(height: 24, color: grey.shade200),
        _row(item),
      ],
      if (items.length > _previewCount)
        TextButton(
          onPressed: () => setState(() => _showAll = !_showAll),
          child: Text(_showAll ? 'Show less' : 'Show all (${items.length})'),
        ),
    ]);
  }

  Widget _row(ListingResponse item) {
    final time = item.timeLabel.isNotEmpty
        ? item.timeLabel
        : timeAgo(item.createdAt?.toIso8601String());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: CustomText.kText(
                      item.name.isEmpty ? 'No name' : item.name,
                      size: 14,
                      lines: 1,
                      weight: FontWeight.w700,
                    ),
                  ),
                  widthSpace8,
                  if (item.status.isNotEmpty)
                    detailsChip(firstCap(item.status), switch (item.status) {
                      'confirmed' || 'completed' => green,
                      'cancelled' => red,
                      _ => deepOrange,
                    })
                  else if (!item.isRead)
                    detailsChip('New', red),
                ],
              ),
              heightSpace2,
              CustomText.kText(
                widget.showAttendees
                    ? '$time • ${item.attendees} attending'
                    : time,
                size: 12,
                color: grey,
              ),
              for (final text in [item.phone, item.email])
                if (text.isNotEmpty) ...[
                  heightSpace2,
                  CustomText.kText(text, size: 13, lines: 1),
                ],
              if (item.message.isNotEmpty) ...[
                heightSpace4,
                CustomText.kText(
                  item.message,
                  size: 13,
                  lines: 4,
                  color: AppColors.subtitle,
                ),
              ],
            ],
          ),
        ),
        if (item.phone.isNotEmpty)
          IconButton(
            tooltip: 'Call',
            onPressed: () => makePhoneCall(item.phone),
            style: IconButton.styleFrom(
              backgroundColor: green.withValues(alpha: .1),
            ),
            icon: const Icon(Icons.call_outlined, size: 20, color: green),
          ),
      ],
    );
  }
}
