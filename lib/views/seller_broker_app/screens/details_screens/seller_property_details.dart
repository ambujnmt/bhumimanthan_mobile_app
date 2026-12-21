import '../../../../utils/app_imports.dart';
import '../../../widgets/html_content.dart';
import '../../helpers/seller_listing.dart';
import '../../widgets/details_widgets.dart';
import '../../widgets/form_widgets.dart';
import '../add_property_screen/property_form_rules.dart';
import 'seller_details_screen.dart';

class SellerPropertyDetails extends StatelessWidget {
  const SellerPropertyDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return SellerDetailsScreen(
      type: SellerListing.property,
      images: (data) => [
        detailText(data, 'main_image'),
        if (data['gallery_images'] case final List images)
          ...images.map((e) => '$e'),
      ].where((e) => e.isNotEmpty).toList(),
      title: (data) => detailText(data, 'title'),
      location: (data) => [
        'location',
        'city',
        'state',
      ].map((e) => detailText(data, e)).where((e) => e.isNotEmpty).join(', '),
      highlight: (data) =>
          '₹${detailAmount(detailText(data, 'price'))}'
          '${detailText(data, 'listing_type') == 'Rent' ? ' / month' : ''}',
      statusChips: (data) => [
        for (final name in const ['listing_type', 'status'])
          if (detailText(data, name).isNotEmpty)
            detailsChip(detailText(data, name), AppColors.secondary),
        if (detailFlag(data, 'is_featured'))
          detailsChip(
            'Featured',
            AppColors.primary,
            icon: Icons.star_border_rounded,
          ),
        if (detailFlag(data, 'is_luxury'))
          detailsChip('Luxury', Colors.purple, icon: Icons.diamond_outlined),
      ],
      sections: _sections,
    );
  }

  List<Widget> _sections(Map data) {
    String nameOf(String key) {
      final value = data[key];
      return value is Map ? detailText(value, 'name') : '';
    }

    final description = detailText(data, 'description');
    final floorPlan = detailText(data, 'floor_plan_image');

    return [
      for (final section in apSections)
        detailsCard(section.title, [
          if (section.title == apBasicSection) ...[
            ('Property ID', detailText(data, 'property_id')),
            ('Category', nameOf('category')),
            ('Property Type', nameOf('sub_category')),
          ],
          if (section.title == apLocationSection) ...[
            ('Locality / Sector', detailText(data, 'location')),
            ('City', detailText(data, 'city')),
            ('State', detailText(data, 'state')),
            ('RERA Number', detailText(data, 'rera_number')),
          ],
          for (final field in [
            ...section.fields,
            if (section.title == apLocationSection) ...apEditLocationFields,
          ])
            // The title is on top, and the description has its own card.
            if (field.name != 'title' && field.name != 'description')
              (field.label, _valueOf(data, field)),
        ]),
      if (description.isNotEmpty)
        formCard('Description', [HtmlContent(data: description)]),
      if (floorPlan.isNotEmpty)
        formCard('Floor Plan', [
          DetailsGallery(images: [floorPlan]),
        ]),
      detailsLinks('Video', [
        for (final name in const ['video_url', 'video_file'])
          (
            Icons.play_circle_outline,
            'Watch property video',
            detailText(data, name),
          ),
      ]),
    ];
  }

  String _valueOf(Map data, ApField field) {
    final value = detailText(data, field.name);
    return switch (field.type) {
      ApFieldType.amount => detailAmount(value),
      ApFieldType.date => detailDate(value),
      _ => value,
    };
  }
}
