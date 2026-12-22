import '../../../../utils/app_imports.dart';
import '../../helpers/seller_listing.dart';
import '../../widgets/details_widgets.dart';
import 'seller_enquiries_controller.dart';

/// Enquiries for the seller's properties or projects, or registrations for
/// their events. The [SellerListing] is passed as route argument.
class SellerEnquiriesScreen extends StatefulWidget {
  const SellerEnquiriesScreen({super.key});

  @override
  State<SellerEnquiriesScreen> createState() => _SellerEnquiriesScreenState();
}

class _SellerEnquiriesScreenState extends State<SellerEnquiriesScreen> {
  final SellerListing _type = Get.arguments as SellerListing;
  late final _con = Get.put(SellerEnquiriesController(_type), tag: _type.name);
  final _scrollController = ScrollController();

  bool get _isEvent => _type == SellerListing.event;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: '${_type.label} Enquiries',
        scrollController: _scrollController,
      ),
      body: Obx(
        () => _con.isLoading.value
            ? AppLoader.widget()
            : _con.errorMessage.value.isNotEmpty
            ? ApiErrorWidget(
                message: _con.errorMessage.value,
                onRetry: _con.load,
              )
            : AppRefreshIndicator(onRefresh: _con.refreshData, child: _list()),
      ),
    );
  }

  Widget _list() {
    final items = _con.shown;
    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppDimentions.defaultScreenPadding,
        AppDimentions.defaultScreenPadding,
        AppDimentions.defaultScreenPadding,
        40,
      ),
      children: [
        // Registrations have no read state.
        if (!_isEvent && _con.enquiries.isNotEmpty) ...[
          Row(
            children: [
              _filterChip('All (${_con.enquiries.length})', false),
              widthSpace8,
              _filterChip('Unread (${_con.unreadCount})', true),
            ],
          ),
          heightSpace12,
        ],
        if (items.isEmpty)
          NoDataAvailable(
            isScrollable: false,
            message: _con.showUnreadOnly.value
                ? 'No unread enquiries.'
                : _isEvent
                ? 'No registrations yet.'
                : 'No enquiries yet.',
          ),
        // SizedBox(
        //   height: 300,
        //   child: Center(
        //     child: CustomText.kText(
        //       _con.showUnreadOnly.value
        //           ? 'No unread enquiries.'
        //           : _isEvent
        //           ? 'No registrations yet.'
        //           : 'No enquiries yet.',
        //       size: 13,
        //       color: grey,
        //     ),
        //   ),
        // ),
        for (final (i, enquiry) in items.indexed) ...[
          if (i > 0) heightSpace12,
          _card(enquiry),
        ],
      ],
    );
  }

  Widget _filterChip(String label, bool unreadOnly) {
    return ChoiceChip(
      label: Text(label),
      selected: _con.showUnreadOnly.value == unreadOnly,
      onSelected: (_) => _con.showUnreadOnly(unreadOnly),
    );
  }

  Widget _card(SellerEnquiry enquiry) {
    final title = enquiry.listingTitle.isNotEmpty
        ? enquiry.listingTitle
        : '${_type.label} #${enquiry.listingId}';
    return Material(
      color: white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
        side: BorderSide(color: grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed(
          SellerRoutes.enquiryDetailsScreen,
          arguments: (_type, enquiry),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: ListingResponseTile(
            item: enquiry.response,
            showAttendees: _isEvent,
            header: InkWell(
              onTap: () => _con.openListing(enquiry),
              child: Row(
                children: [
                  Icon(_icon, size: 15, color: AppColors.primary),
                  widthSpace4,
                  Flexible(
                    child: CustomText.kText(
                      title,
                      size: 12,
                      lines: 1,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData get _icon => switch (_type) {
    SellerListing.property => Icons.home_work_outlined,
    SellerListing.project => Icons.apartment_outlined,
    SellerListing.event => Icons.event_outlined,
  };
}
