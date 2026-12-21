import '../../../../utils/app_imports.dart';
import '../../helpers/form_helper.dart';
import '../../helpers/seller_listing.dart';
import '../../widgets/details_widgets.dart';
import '../../widgets/form_widgets.dart';
import 'seller_details_screen.dart';

class SellerProjectDetails extends StatelessWidget {
  const SellerProjectDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return SellerDetailsScreen(
      type: SellerListing.project,
      images: (data) => [
        detailText(data, 'image'),
        if (data['gallery_images'] case final List images)
          ...images.map((e) => '$e'),
      ].where((e) => e.isNotEmpty).toList(),
      title: (data) => detailText(data, 'name'),
      location: (data) => [
        'location',
        'city',
        'state',
      ].map((e) => detailText(data, e)).where((e) => e.isNotEmpty).join(', '),
      highlight: (data) => projectPrice(
        detailText(data, 'price_label'),
        detailText(data, 'starting_price'),
      ),
      statusChips: (data) => [
        if (detailText(data, 'launch_status').isNotEmpty)
          detailsChip(detailText(data, 'launch_status'), AppColors.secondary),
      ],
      sections: _sections,
    );
  }

  List<Widget> _sections(Map data) {
    final description = detailText(data, 'description');
    final startingPrice = detailText(data, 'starting_price');
    return [
      detailsCard('Project Details', [
        ('Builder / Developer', detailText(data, 'builder_name')),
        ('Configuration', detailText(data, 'configuration')),
        ('Launch Status', detailText(data, 'launch_status')),
        (
          'Starting Price',
          startingPrice.isEmpty ? '' : '₹${detailAmount(startingPrice)}',
        ),
        ('Price Text', detailText(data, 'price_label')),
        ('Display Order', detailText(data, 'sort_order')),
      ]),
      detailsCard('Location Details', [
        ('Locality / Sector', detailText(data, 'location')),
        ('City', detailText(data, 'city')),
        ('State', detailText(data, 'state')),
      ]),
      if (description.isNotEmpty)
        formCard('Description', [
          CustomText.kText(description, size: 14, lines: null),
        ]),
      detailsLinks('Link', [
        (Icons.link, 'Open project link', detailText(data, 'link')),
      ]),
    ];
  }
}
