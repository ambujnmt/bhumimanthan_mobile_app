import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/app_imports.dart';
import '../models/listing_response_model.dart';
import 'form_widgets.dart';

// Widgets and helpers shared by the property, project and event details.

/// Text of a field, empty when it is missing.
String detailText(Map data, String name) => data[name]?.toString().trim() ?? '';

bool detailFlag(Map data, String name) =>
    data[name] == true || '${data[name]}' == '1';

String detailDate(String value, {bool withTime = false}) {
  final date = DateTime.tryParse(value)?.toLocal();
  if (date == null) return value;
  return DateFormat(
    withTime ? 'd MMM yyyy, h:mm a' : 'd MMM yyyy',
  ).format(date);
}

/// "1500000.00" becomes "15,00,000".
String detailAmount(String value) {
  final amount = double.tryParse(value);
  return amount == null
      ? value
      : NumberFormat('#,##,##0.##', 'en_IN').format(amount);
}

/// Card with label / value rows. Empty values are left out, and so is the card
/// when nothing is left.
Widget detailsCard(String title, List<(String, String)> rows) {
  final filled = rows.where((e) => e.$2.isNotEmpty).toList();
  if (filled.isEmpty) return const SizedBox();
  return formCard(title, [
    for (final (label, value) in filled)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: CustomText.kText(label, size: 13, color: grey),
            ),
            widthSpace10,
            Expanded(
              flex: 3,
              child: CustomText.kText(
                value,
                size: 13,
                lines: null,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
  ]);
}

/// Buttons that open web links. Values that are not links are left out.
Widget detailsLinks(String title, List<(IconData, String, String)> links) {
  final valid = links
      .where((e) => e.$3.startsWith(RegExp('https?://')))
      .toList();
  if (valid.isEmpty) return const SizedBox();
  return formCard(title, [
    for (final (icon, label, url) in valid)
      InkWell(
        onTap: () async {
          try {
            if (await launchUrl(
              Uri.parse(url),
              mode: LaunchMode.externalApplication,
            )) {
              return;
            }
          } catch (e) {
            debugPrint('Error opening $url: $e');
          }
          AppToast.error('Unable to open the link.');
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              widthSpace10,
              Expanded(child: CustomText.kText(label, size: 14)),
              const Icon(Icons.open_in_new, size: 16, color: grey),
            ],
          ),
        ),
      ),
  ]);
}

Widget detailsChip(String text, Color color, {IconData? icon}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 14, color: color), widthSpace4],
        Flexible(
          child: CustomText.kText(
            text,
            size: 12,
            lines: 1,
            color: color,
            weight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// Tells the seller whether buyers can see the listing, and why not.
class DetailsStatusCard extends StatelessWidget {
  final Map data;

  /// "property", "project" or "event".
  final String name;

  /// Chips next to the approval and active ones.
  final List<Widget> chips;

  /// True for an event that has ended.
  final bool isOver;

  const DetailsStatusCard({
    super.key,
    required this.data,
    required this.name,
    this.chips = const [],
    this.isOver = false,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = detailFlag(data, 'is_active');
    final note = detailText(data, 'approval_note');
    // The website also treats a missing status as approved.
    final approval = detailText(data, 'approval_status').isEmpty
        ? 'approved'
        : detailText(data, 'approval_status');

    final (approvalLabel, approvalColor, approvalIcon) = switch (approval) {
      'approved' => ('Approved', green, Icons.verified_outlined),
      'pending' => ('Pending approval', deepOrange, Icons.hourglass_top),
      'rejected' => ('Rejected', red, Icons.cancel_outlined),
      'changes_requested' => (
        'Changes requested',
        Colors.blue.shade700,
        Icons.edit_note,
      ),
      _ => (firstCap(approval.replaceAll('_', ' ')), grey, Icons.info_outline),
    };

    final (title, message, color, icon) = switch (approval) {
      'pending' => (
        'Waiting for admin approval',
        'Admin is reviewing this $name. Buyers can see it only after approval.',
        approvalColor,
        approvalIcon,
      ),
      'rejected' => (
        'Rejected by admin',
        'Update the $name and save it to send it for approval again.',
        approvalColor,
        approvalIcon,
      ),
      'changes_requested' => (
        'Admin asked for changes',
        'Make the changes and save the $name to send it for approval again.',
        approvalColor,
        approvalIcon,
      ),
      _ when approval != 'approved' => (
        approvalLabel,
        'This $name is not approved yet.',
        approvalColor,
        approvalIcon,
      ),
      _ when detailFlag(data, 'hidden_by_owner_status') => (
        'Hidden from website',
        'Your account is blocked or inactive. Please contact admin.',
        red,
        Icons.visibility_off_outlined,
      ),
      _ when !isActive => (
        'Hidden from website',
        'It is approved but inactive, so buyers cannot see it.',
        grey.shade700,
        Icons.visibility_off_outlined,
      ),
      _ when isOver => (
        'Event is over',
        'The last date of this event has passed.',
        grey.shade700,
        Icons.event_busy_outlined,
      ),
      _ => (
        'Live on website',
        'Buyers can see this $name.',
        green,
        Icons.public,
      ),
    };

    return formCard('Status', [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            widthSpace12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.kText(
                    title,
                    color: color,
                    weight: FontWeight.w700,
                  ),
                  heightSpace2,
                  CustomText.kText(message, size: 12, lines: 3),
                ],
              ),
            ),
          ],
        ),
      ),
      heightSpace12,
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          detailsChip(approvalLabel, approvalColor, icon: approvalIcon),
          detailsChip(
            isActive ? 'Active' : 'Inactive',
            isActive ? green : red,
            icon: isActive
                ? Icons.toggle_on_outlined
                : Icons.toggle_off_outlined,
          ),
          ...chips,
        ],
      ),
      if (note.isNotEmpty) ...[
        heightSpace12,
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: orange.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
          ),
          child: CustomText.kText(
            'Admin note: $note',
            size: 13,
            lines: null,
            color: deepOrange,
          ),
        ),
      ],
      heightSpace12,
      for (final (label, key) in const [
        ('Created', 'created_at'),
        ('Last sent for approval', 'submitted_at'),
        ('Last reviewed by admin', 'reviewed_at'),
        ('Last updated', 'updated_at'),
      ])
        if (detailText(data, key).isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(child: CustomText.kText(label, size: 12, color: grey)),
                CustomText.kText(
                  detailDate(detailText(data, key), withTime: true),
                  size: 12,
                ),
              ],
            ),
          ),
    ]);
  }
}

/// Swipeable pictures. Tap one to open it full screen.
class DetailsGallery extends StatefulWidget {
  final List<String> images;

  const DetailsGallery({super.key, required this.images});

  @override
  State<DetailsGallery> createState() => _DetailsGalleryState();
}

class _DetailsGalleryState extends State<DetailsGallery> {
  final _index = 0.obs;

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimentions.boxRadiusL),
      child: SizedBox(
        height: 210,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (images.isEmpty)
              const AppNetworkImage(fit: BoxFit.cover)
            else
              PageView.builder(
                itemCount: images.length,
                onPageChanged: _index.call,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => Get.toNamed(
                    AppRoutes.imageViewScreen,
                    arguments: images[i],
                  ),
                  child: AppNetworkImage(imgUrl: images[i], fit: BoxFit.cover),
                ),
              ),
            if (images.length > 1)
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Obx(
                    () => CustomText.kText(
                      // The list can be shorter after an edit.
                      '${(_index.value + 1).clamp(1, images.length)}'
                      '/${images.length}',
                      size: 12,
                      color: white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One enquiry, registration or visit booking: who, when, how to reach them,
/// and a call button. [header] goes above the name, such as the listing title.
class ListingResponseTile extends StatelessWidget {
  final ListingResponse item;
  final bool showAttendees;
  final Widget? header;

  const ListingResponseTile({
    super.key,
    required this.item,
    this.showAttendees = false,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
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
              if (header != null) ...[header!, heightSpace6],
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
                showAttendees ? '$time • ${item.attendees} attending' : time,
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
