import 'package:intl/intl.dart';

import '../../../../../utils/app_imports.dart';
import '../../../models/propertiy_details_model.dart';
import '../property_details_screen_controller.dart';

/// Top of the property page: tags, title, price, key facts and the compare
/// and enquiry buttons.
class PdsHeaderWidget extends StatelessWidget {
  const PdsHeaderWidget({super.key, required this.con});
  final PropertyDetailsScreenController con;

  @override
  Widget build(BuildContext context) {
    final p = con.data.value!;
    final isRent = p.listingType.toLowerCase() == 'rent';
    final address = [
      p.location,
      p.city,
      p.state,
    ].where((e) => e.trim().isNotEmpty).join(', ');
    final pricePerSqft = num.tryParse(p.pricePerSqft) ?? 0;
    final deposit = num.tryParse(p.securityDeposit) ?? 0;
    final facts = _facts(p);
    final tags = <Widget>[
      if (p.listingType.isNotEmpty)
        _Tag(
          text: 'For ${p.listingType}',
          color: isRent ? Colors.teal.shade700 : AppColors.primary,
          filled: true,
        ),
      for (final text in {p.configuration, p.propertyType})
        if (text.trim().isNotEmpty) _Tag(text: text, color: black),
      if (p.isFeatured)
        _Tag(
          text: 'Featured',
          icon: Icons.star_rounded,
          color: Colors.amber.shade800,
        ),
      if (p.isLuxury)
        _Tag(
          text: 'Luxury',
          icon: Icons.diamond_outlined,
          color: Colors.deepPurple,
        ),
      if (p.badge?.trim().isNotEmpty ?? false)
        _Tag(
          text: p.badge!.trim(),
          icon: Icons.local_offer_outlined,
          color: Colors.red.shade600,
        ),
      if (p.reraNumber.isNotEmpty)
        _Tag(
          text: 'RERA Registered',
          icon: Icons.verified_outlined,
          color: Colors.green.shade700,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heightSpace17,
        CustomText.kText(
          p.title,
          size: 24,
          lines: 3,
          weight: FontWeight.w700,
          family: CustomFonts.outfit,
          color: black,
        ),
        if (address.isNotEmpty) ...[
          heightSpace8,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Image.asset(
                  Images.mapPinIcon,
                  height: 15,
                  width: 15,
                  color: AppColors.subtitle,
                ),
              ),
              widthSpace5,
              Expanded(
                child: CustomText.kText(
                  address,
                  size: 14,
                  color: AppColors.subtitle,
                ),
              ),
            ],
          ),
        ],
        heightSpace15,

        // Price, and the buttons.
        Container(
          padding: const EdgeInsets.all(16),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText.kText(
                          isRent ? 'RENT' : 'PRICE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: AppColors.subtitle,
                          ),
                        ),
                        heightSpace3,
                        Text.rich(
                          TextSpan(
                            text: formatShortPrice(p.price),
                            children: [
                              if (isRent)
                                TextSpan(
                                  text: ' /month',
                                  style: CustomText.kTextStyle(
                                    size: 14,
                                    color: AppColors.subtitle,
                                  ),
                                ),
                            ],
                          ),
                          style: CustomText.kTextStyle(
                            size: 28,
                            color: AppColors.primary,
                            weight: FontWeight.w800,
                            family: CustomFonts.outfit,
                          ),
                        ),
                        if (pricePerSqft > 0)
                          CustomText.kText(
                            '${formatShortPrice(pricePerSqft)} per sq.ft',
                            size: 13,
                            weight: FontWeight.w600,
                            color: black,
                          ),
                        if (isRent && deposit > 0)
                          CustomText.kText(
                            '${formatShortPrice(deposit)} security deposit',
                            size: 13,
                            weight: FontWeight.w600,
                            color: black,
                          ),
                      ],
                    ),
                  ),
                  if (p.status.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: Colors.green.shade700,
                          ),
                          const SizedBox(width: 4),
                          CustomText.kText(
                            p.status,
                            size: 12,
                            lines: 1,
                            weight: FontWeight.w700,
                            color: Colors.green.shade800,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              heightSpace8,
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: AppColors.subtitle,
                  ),
                  const SizedBox(width: 4),
                  CustomText.kText(
                    'Posted ${timeAgo(p.createdAt)}',
                    size: 12,
                    color: AppColors.subtitle,
                  ),
                  const Spacer(),
                  Material(
                    color: white,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => copyToClipboard(p.propertyId),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: grey.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomText.kText(
                              p.propertyId,
                              size: 12,
                              lines: 1,
                              weight: FontWeight.w700,
                              color: black,
                            ),
                            widthSpace5,
                            Icon(
                              Icons.copy_rounded,
                              size: 14,
                              color: grey.shade600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              heightSpace15,
              Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Obx(
                      () => CustomButton(
                        height: 48,
                        radiusVal: 12,
                        text: con.addedToCompare.value
                            ? 'Remove Compare'
                            : 'Add to Compare',
                        textSize: 15,
                        textColor: black,
                        loaderColor: black,
                        color: transparent,
                        border: Border.all(color: grey.shade400),
                        onTap: () => UserController.user.value == null
                            ? Get.toNamed(AppRoutes.loginScreen)
                            : con.toggleCompare(),
                      ),
                    ),
                  ),
                  widthSpace10,
                  Expanded(
                    flex: 4,
                    child: CustomButton(
                      height: 48,
                      radiusVal: 12,
                      text: 'Enquiry',
                      textSize: 15,
                      onTap: () => Get.toNamed(
                        AppRoutes.propertyEnquiryScreen,
                        arguments: {
                          "lead_type": "property",
                          "source": "property_detail",
                          "property_id": p.id,
                          "message":
                              "I am interested in this property. Please call me.",
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Tags of the listing.
        if (tags.isNotEmpty) ...[
          heightSpace15,
          Wrap(spacing: 8, runSpacing: 8, children: tags),
        ],

        // Key facts at a glance, three in a row.
        if (facts.isNotEmpty) ...[
          heightSpace15,
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 10.0;
              final width = (constraints.maxWidth - gap * 2) / 3;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (icon, value, label) in facts)
                    SizedBox(
                      width: width,
                      child: _FactChip(icon: icon, value: value, label: label),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  /// The most asked-about facts, in order. Missing ones are left out.
  List<(IconData, String, String)> _facts(PropertyDetailsModel p) {
    final area = [
      ('Super Area', p.superArea),
      ('Carpet Area', p.carpetArea),
      ('Plot Area', p.plotArea),
    ].map((e) => (e.$1, num.tryParse(e.$2) ?? 0)).where((e) => e.$2 > 0);
    final floor = int.tryParse(p.floor);
    return [
      if (p.bedrooms > 0) (Icons.bed_outlined, '${p.bedrooms}', 'Bedrooms'),
      if (p.bathrooms > 0)
        (Icons.bathtub_outlined, '${p.bathrooms}', 'Bathrooms'),
      if (area.isNotEmpty)
        (
          Icons.square_foot_rounded,
          '${NumberFormat('#,##,##0.##', 'en_IN').format(area.first.$2)} sq.ft',
          area.first.$1,
        ),
      if (p.furnishing.isNotEmpty)
        (Icons.chair_outlined, p.furnishing, 'Furnishing'),
      if (p.facing.isNotEmpty) (Icons.explore_outlined, p.facing, 'Facing'),
      if (floor != null)
        (
          Icons.stairs_outlined,
          p.totalFloors > 0 ? '$floor of ${p.totalFloors}' : '$floor',
          'Floor',
        ),
      if (p.parking.isNotEmpty)
        (Icons.local_parking_rounded, p.parking, 'Parking'),
      if (p.ownership?.trim().isNotEmpty ?? false)
        (Icons.gavel_rounded, p.ownership!, 'Ownership'),
    ];
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool filled;

  const _Tag({
    required this.text,
    required this.color,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 3),
          ],
          CustomText.kText(
            text,
            size: 12,
            lines: 1,
            weight: FontWeight.w700,
            color: fg,
          ),
        ],
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _FactChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    // Same height for every chip, so that the rows line up.
    return Container(
      height: 100,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const Spacer(),
          CustomText.kText(
            value,
            size: 13,
            lines: 2,
            weight: FontWeight.w800,
            color: black,
          ),
          heightSpace2,
          CustomText.kText(
            label,
            size: 11,
            lines: 1,
            color: AppColors.subtitle,
          ),
        ],
      ),
    );
  }
}
