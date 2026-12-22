import 'package:url_launcher/url_launcher.dart';

import '../../../../utils/app_imports.dart';
import '../../helpers/seller_listing.dart';
import '../../widgets/details_widgets.dart';
import '../../widgets/form_widgets.dart';
import 'seller_enquiries_controller.dart';

/// One enquiry, or event registration, with ways to reach the person. The
/// listing kind and the [SellerEnquiry] are passed as route argument.
class SellerEnquiryDetailsScreen extends StatefulWidget {
  const SellerEnquiryDetailsScreen({super.key});

  @override
  State<SellerEnquiryDetailsScreen> createState() =>
      _SellerEnquiryDetailsScreenState();
}

class _SellerEnquiryDetailsScreenState
    extends State<SellerEnquiryDetailsScreen> {
  final (SellerListing, SellerEnquiry) _args =
      Get.arguments as (SellerListing, SellerEnquiry);
  final _scrollController = ScrollController();

  SellerListing get _type => _args.$1;
  SellerEnquiry get _enquiry => _args.$2;
  bool get _isEvent => _type == SellerListing.event;

  String get _phone => _enquiry.response.phone;
  String get _email => _enquiry.response.email;

  String get _listingTitle => _enquiry.listingTitle.isNotEmpty
      ? _enquiry.listingTitle
      : '${_type.label} #${_enquiry.listingId}';

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- actions

  /// WhatsApp needs the country code: a 10 digit number is taken as Indian.
  void _openWhatsApp() {
    var digits = _phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) digits = '91$digits';
    final text = _isEvent
        ? 'Hi ${_enquiry.response.name}, thanks for registering for $_listingTitle.'
        : 'Hi ${_enquiry.response.name}, thanks for your enquiry about $_listingTitle.';
    _launch(
      Uri.https('wa.me', '/$digits', {'text': text}),
      'Unable to open WhatsApp.',
    );
  }

  void _sendEmail() {
    _launch(
      Uri(
        scheme: 'mailto',
        path: _email,
        query: 'subject=${Uri.encodeComponent('Regarding $_listingTitle')}',
      ),
      'No email app found.',
    );
  }

  Future<void> _launch(Uri uri, String error) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (e) {
      debugPrint('Error opening $uri: $e');
    }
    AppToast.error(error);
  }

  // --------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: _isEvent ? 'Registration Details' : 'Enquiry Details',
        scrollController: _scrollController,
      ),
      body: ListView(
        controller: _scrollController,
        padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
        children: [
          _personCard(),
          if (_phone.isNotEmpty || _email.isNotEmpty) _contactCard(),
          if (_enquiry.response.message.isNotEmpty)
            formCard('Message', [
              CustomText.kText(
                _enquiry.response.message,
                size: 14,
                lines: 100,
                color: AppColors.subtitle,
              ),
            ]),
          _listingCard(),
        ],
      ),
      bottomNavigationBar: _phone.isEmpty ? null : _bottomBar(),
    );
  }

  Widget _personCard() {
    final item = _enquiry.response;
    final name = item.name.isEmpty ? 'No name' : item.name;
    return formCard(_isEvent ? 'Registered By' : 'Enquiry From', [
      Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.primary.withValues(alpha: .1),
            child: CustomText.kText(
              name[0].toUpperCase(),
              size: 20,
              weight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          widthSpace12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText.kText(
                  name,
                  size: 17,
                  lines: 2,
                  weight: FontWeight.w700,
                ),
                heightSpace4,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (item.status.isNotEmpty)
                      detailsChip(firstCap(item.status), deepOrange)
                    else if (!_isEvent)
                      item.isRead
                          ? detailsChip('Read', green)
                          : detailsChip('New', red),
                    if (_isEvent)
                      detailsChip(
                        '${item.attendees} attending',
                        Colors.teal,
                        icon: Icons.groups_outlined,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      if (item.createdAt != null) ...[
        heightSpace14,
        Row(
          children: [
            const Icon(Icons.schedule, size: 16, color: grey),
            widthSpace6,
            Expanded(
              child: CustomText.kText(
                '${detailDate(item.createdAt!.toIso8601String(), withTime: true)}'
                ' • ${timeAgo(item.createdAt!.toIso8601String())}',
                size: 13,
                color: grey,
              ),
            ),
          ],
        ),
      ],
    ]);
  }

  Widget _contactCard() {
    return formCard('Contact', [
      if (_phone.isNotEmpty)
        _contactRow(Icons.phone_outlined, _phone, 'Phone number copied.'),
      if (_phone.isNotEmpty && _email.isNotEmpty)
        Divider(height: 20, color: grey.shade200),
      if (_email.isNotEmpty)
        _contactRow(Icons.email_outlined, _email, 'Email copied.'),
      heightSpace14,
      Row(
        children: [
          if (_phone.isNotEmpty) ...[
            _actionButton(Icons.call_outlined, 'Call', green, () {
              makePhoneCall(_phone);
            }),
            _actionButton(
              Icons.chat_outlined,
              'WhatsApp',
              const Color(0xff25D366),
              _openWhatsApp,
            ),
            // _actionButton(Icons.sms_outlined, 'SMS', Colors.indigo, () {
            //   _launch(Uri(scheme: 'sms', path: _phone), 'Unable to open SMS.');
            // }),
          ],
          if (_email.isNotEmpty)
            _actionButton(
              Icons.email_outlined,
              'Email',
              AppColors.primary,
              _sendEmail,
            ),
        ],
      ),
    ]);
  }

  Widget _contactRow(IconData icon, String value, String copiedMessage) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        widthSpace10,
        Expanded(child: CustomText.kText(value, size: 14, lines: 2)),
        IconButton(
          tooltip: 'Copy',
          visualDensity: VisualDensity.compact,
          onPressed: () => copyToClipboard(value, message: copiedMessage),
          icon: const Icon(Icons.copy_rounded, size: 18, color: grey),
        ),
      ],
    );
  }

  Widget _actionButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              heightSpace6,
              CustomText.kText(label, size: 12, weight: FontWeight.w600),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listingCard() {
    return formCard(_isEvent ? 'Registered For' : 'Enquiry For', [
      InkWell(
        onTap: () => _type.openDetails(_enquiry.listingId),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(switch (_type) {
                SellerListing.property => Icons.home_work_outlined,
                SellerListing.project => Icons.apartment_outlined,
                SellerListing.event => Icons.event_outlined,
              }, color: AppColors.primary),
            ),
            widthSpace12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.kText(
                    _listingTitle,
                    size: 14,
                    lines: 2,
                    weight: FontWeight.w600,
                  ),
                  heightSpace2,
                  CustomText.kText(
                    'View ${_type.label.toLowerCase()} details',
                    size: 12,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: grey),
          ],
        ),
      ),
    ]);
  }

  Widget _bottomBar() {
    return CustomBottomNavContainer(
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'WhatsApp',
              textSize: 15,
              color: white,
              textColor: const Color(0xff128C7E),
              border: Border.all(
                color: const Color(0xff128C7E).withValues(alpha: .4),
              ),
              onTap: _openWhatsApp,
            ),
          ),
          widthSpace12,
          Expanded(
            flex: 2,
            child: CustomButton(
              text: 'Call Now',
              leftIcon: Icons.call,
              onTap: () => makePhoneCall(_phone),
            ),
          ),
        ],
      ),
    );
  }
}
