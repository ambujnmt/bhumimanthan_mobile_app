import 'package:bhumi_manthan/views/customer_app/screens/project_details_screen/project_details_screen_controller.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/project_details_model.dart';
import '../../../../../utils/app_imports.dart';
import '../../../../widgets/html_content.dart';
import '../../property_details_screen/widgets/pds_about_widget.dart';

class PrjctdsPanelWidget extends StatefulWidget {
  final ScrollController? sc;

  const PrjctdsPanelWidget({super.key, this.sc});

  @override
  State<PrjctdsPanelWidget> createState() => _PrjctdsPanelWidgetState();
}

class _PrjctdsPanelWidgetState extends State<PrjctdsPanelWidget> {
  final _con = Get.find<ProjectDetailsScreenController>();

  @override
  Widget build(BuildContext context) {
    final ProjectDetailsModel project = _con.data.value!;
    final price =
        _text(project.priceLabel) ?? formatProjectPrice(project.startingPrice);
    final hasPrice = price != priceOnRequest;
    final status = _text(project.launchStatus);
    final configuration = _text(project.configuration);
    final builder = _text(project.builderName);
    final description = _text(project.description);
    final link = _text(project.link);
    final address = [
      _text(project.location),
      _text(project.city),
      _text(project.state),
    ].whereType<String>().join(', ');
    final listedOn = DateTime.tryParse(project.createdAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (status != null)
              _Pill(
                icon: Icons.rocket_launch_rounded,
                text: status,
                color: _statusColor(status),
              ),
            if (configuration != null)
              _Pill(
                icon: Icons.king_bed_outlined,
                text: configuration,
                color: AppColors.primary,
              ),
          ],
        ),
        heightSpace12,
        CustomText.kText(
          project.name,
          size: 24,
          lines: 3,
          weight: FontWeight.w700,
          family: CustomFonts.outfit,
          color: black,
        ),
        if (builder != null) ...[
          heightSpace5,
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
                    text: 'by ',
                    style: TextStyle(fontSize: 13, color: AppColors.subtitle),
                    children: [
                      TextSpan(
                        text: builder,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: black,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
        if (address.isNotEmpty) ...[
          heightSpace8,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 17,
                color: AppColors.subtitle,
              ),
              widthSpace5,
              Expanded(
                child: CustomText.kText(
                  address,
                  size: 13,
                  color: AppColors.subtitle,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),

        // Price and enquiry.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: .12),
                AppColors.primary.withValues(alpha: .03),
              ],
            ),
            border: Border.all(color: AppColors.primary.withValues(alpha: .25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomText.kText(
                hasPrice ? 'STARTING PRICE' : 'PRICE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.subtitle,
                ),
              ),
              heightSpace4,
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: CustomText.kText(
                      price,
                      size: hasPrice ? 28 : 24,
                      lines: 1,
                      family: CustomFonts.outfit,
                      weight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  if (hasPrice && _text(project.priceLabel) == null) ...[
                    widthSpace5,
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: CustomText.kText(
                        'onwards',
                        size: 13,
                        color: AppColors.subtitle,
                      ),
                    ),
                  ],
                ],
              ),
              if (!hasPrice) ...[
                heightSpace3,
                CustomText.kText(
                  'Send an enquiry to get the latest price list.',
                  size: 12,
                  color: AppColors.subtitle,
                ),
              ],
              heightSpace15,
              CustomButton(
                text: 'Enquire Now',
                leftIcon: Icons.mail_outline_rounded,
                radiusVal: 12,
                height: 48,
                onTap: () => Get.toNamed(
                  AppRoutes.propertyEnquiryScreen,
                  arguments: {
                    "lead_type": "project",
                    "source": "project_detail",
                    "project_id": project.id,
                    "message": "Please share the price list and brochure.",
                  },
                ),
              ),
            ],
          ),
        ),

        // Key facts.
        _SectionTitle('Project Overview'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.9,
          children: [
            _FactTile(
              icon: Icons.business_rounded,
              label: 'Developer',
              value: builder,
            ),
            _FactTile(
              icon: Icons.apartment_rounded,
              label: 'Configuration',
              value: configuration,
            ),
            _FactTile(
              icon: Icons.flag_rounded,
              label: 'Launch Status',
              value: status,
            ),
            _FactTile(
              icon: Icons.location_city_rounded,
              label: 'City',
              value: _text(project.city),
            ),
          ],
        ),

        if (description != null) ...[
          _SectionTitle('About This Project'),
          // HTML from the API, shown like the property's description.
          _Card(
            child: ExpandableContent(
              collapsedHeight: 160,
              child: HtmlContent(data: description),
            ),
          ),
        ],

        if (project.galleryImages.isNotEmpty) ...[
          _SectionTitle('Project Gallery'),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: project.galleryImages.length,
              separatorBuilder: (_, _) => widthSpace10,
              itemBuilder: (context, index) {
                final url = project.galleryImages[index];
                return GestureDetector(
                  onTap: () =>
                      Get.toNamed(AppRoutes.imageViewScreen, arguments: url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AppNetworkImage(
                      imgUrl: url,
                      width: 200,
                      height: 140,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],

        if (_position(project) case final position?) ...[
          _SectionTitle('Location & Map'),
          _ProjectMap(position: position, address: address),
        ],

        _SectionTitle('Project Details'),
        _Card(
          child: Column(
            children: [
              _detailRow('Project ID', '${project.id}'),
              _detailRow('Builder', builder),
              _detailRow('Location', _text(project.location)),
              _detailRow('City', _text(project.city)),
              _detailRow('State', _text(project.state)),
              _detailRow(
                'Listed On',
                listedOn == null ? null : formatDateDMY(listedOn.toLocal()),
                isLast: true,
              ),
            ],
          ),
        ),

        if (link != null) ...[
          heightSpace15,
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () =>
                  _openUrl(link, 'Unable to open the project website.'),
              icon: const Icon(Icons.language_rounded, size: 18),
              label: const Text('Visit Project Website'),
              style: OutlinedButton.styleFrom(
                foregroundColor: black,
                side: BorderSide(color: grey.shade300),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
        const SizedBox(height: 40),
      ],
    );
  }
}

/// The text, or null when it is missing or blank.
String? _text(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}

Color _statusColor(String status) {
  final value = status.toLowerCase();
  if (value.contains('ready')) return Colors.green.shade700;
  if (value.contains('pre')) return Colors.deepPurple;
  if (value.contains('construction')) return Colors.amber.shade800;
  if (value.contains('new')) return Colors.teal.shade700;
  return AppColors.secondary;
}

/// Null when the API has no usable latitude and longitude.
LatLng? _position(ProjectDetailsModel project) {
  final lat = double.tryParse(project.latitude.trim());
  final lng = double.tryParse(project.longitude.trim());
  if (lat == null || lng == null) return null;
  if (lat.abs() > 90 || lng.abs() > 180) return null;
  if (lat == 0 && lng == 0) return null;
  return LatLng(lat, lng);
}

Future<void> _openUrl(String url, String error) async {
  final uri = Uri.tryParse(url.startsWith('http') ? url : 'https://$url');
  try {
    if (uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (e) {
    debugPrint('Error opening $url: $e');
  }
  AppToast.error(error);
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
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

/// White rounded card with a soft shadow.
class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Card({required this.child}) : padding = const EdgeInsets.all(14);

  const _Card.flat({required this.child}) : padding = EdgeInsets.zero;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      clipBehavior: Clip.antiAlias,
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

class _FactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;

  const _FactTile({required this.icon, required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          widthSpace10,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText.kText(
                  label,
                  size: 11,
                  lines: 1,
                  color: AppColors.subtitle,
                ),
                heightSpace3,
                CustomText.kText(
                  value ?? '-',
                  size: 14,
                  lines: 2,
                  weight: FontWeight.w700,
                  color: black,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _detailRow(String label, String? value, {bool isLast = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: isLast ? null : Border(bottom: BorderSide(color: grey.shade100)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: CustomText.kText(label, size: 14, color: AppColors.subtitle),
        ),
        widthSpace15,
        Expanded(
          child: CustomText.kText(
            value ?? 'Not available',
            size: 14,
            align: TextAlign.end,
            weight: FontWeight.w700,
            color: value == null ? AppColors.subtitle : black,
          ),
        ),
      ],
    ),
  );
}

/// Still map of the project with its address and a directions button.
class _ProjectMap extends StatefulWidget {
  final LatLng position;
  final String address;

  const _ProjectMap({required this.position, required this.address});

  @override
  State<_ProjectMap> createState() => _ProjectMapState();
}

class _ProjectMapState extends State<_ProjectMap> {
  /// The map is added after the page has opened, so opening stays smooth.
  bool _showMap = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _showMap = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final position = widget.position;
    return _Card.flat(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 170,
            child: !_showMap
                ? AppLoader.widget(size: 28)
                : IgnorePointer(
                    child: GoogleMap(
                      key: ValueKey(position),
                      initialCameraPosition: CameraPosition(
                        target: position,
                        zoom: 14,
                      ),
                      markers: {
                        Marker(
                          markerId: const MarkerId('project'),
                          position: position,
                        ),
                      },
                      liteModeEnabled: true,
                      mapToolbarEnabled: false,
                      compassEnabled: false,
                      rotateGesturesEnabled: false,
                      scrollGesturesEnabled: false,
                      tiltGesturesEnabled: false,
                      zoomControlsEnabled: false,
                      zoomGesturesEnabled: false,
                      myLocationButtonEnabled: false,
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 20,
                  color: Colors.red.shade600,
                ),
                widthSpace8,
                Expanded(
                  child: CustomText.kText(
                    widget.address,
                    size: 13,
                    weight: FontWeight.w600,
                    color: black,
                  ),
                ),
                widthSpace8,
                FilledButton.icon(
                  onPressed: () => _openUrl(
                    Uri.https('www.google.com', '/maps/dir/', {
                      'api': '1',
                      'destination':
                          '${position.latitude},${position.longitude}',
                    }).toString(),
                    'Unable to open maps.',
                  ),
                  icon: const Icon(Icons.directions_rounded, size: 18),
                  label: const Text('Directions'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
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
