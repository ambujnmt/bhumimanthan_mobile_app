import 'package:intl/intl.dart';

import '../../../../../utils/app_imports.dart';
import '../../../models/propertiy_details_model.dart';
import '../property_details_screen_controller.dart';

/// Every detail the property has, and its rent or PG terms. Rows without a
/// value are left out.
class PdsPropertyDetails extends StatelessWidget {
  const PdsPropertyDetails({super.key, required this.con});
  final PropertyDetailsScreenController con;

  @override
  Widget build(BuildContext context) {
    final p = con.data.value!;
    final rentRows = _rentRows(p);
    return Column(
      children: [
        _section('Property Details', _detailRows(p)),
        if (rentRows.isNotEmpty) ...[
          heightSpace14,
          _section(
            p.pgSharing.isNotEmpty || p.pgGender.isNotEmpty
                ? 'Rent & PG Details'
                : 'Rent Details',
            rentRows,
          ),
        ],
      ],
    );
  }

  List<(String, String)> _detailRows(PropertyDetailsModel p) {
    final floor = int.tryParse(p.floor)?.ordinal ?? p.floor;
    final pricePerSqft = num.tryParse(p.pricePerSqft) ?? 0;
    return [
      ('Listing Type', p.listingType),
      ('Category', p.category),
      ('Property Type', p.propertyType),
      ('Configuration', p.configuration),
      ('Status', p.status),
      if (p.bedrooms > 0) ('Bedrooms', '${p.bedrooms}'),
      if (p.bathrooms > 0) ('Bathrooms', '${p.bathrooms}'),
      if (_isNonZero(p.balconies)) ('Balconies', p.balconies),
      ('Super Area', _area(p.superArea)),
      ('Carpet Area', _area(p.carpetArea)),
      ('Plot Area', _area(p.plotArea)),
      if (pricePerSqft > 0)
        ('Price per sq.ft', formatPrice(pricePerSqft, decimalDigits: 0)),
      (
        'Floor',
        floor.isEmpty
            ? ''
            : p.totalFloors > 0
            ? '$floor of ${p.totalFloors}'
            : floor,
      ),
      if (p.floor.isEmpty && p.totalFloors > 0)
        ('Total Floors', '${p.totalFloors}'),
      ('Facing', p.facing),
      ('Furnishing', p.furnishing),
      ('Parking', p.parking),
      ('Ownership', p.ownership ?? ''),
      ('Age of Property', p.ageOfProperty ?? ''),
      ('Project', p.project),
      ('RERA Number', p.reraNumber),
    ];
  }

  List<(String, String)> _rentRows(PropertyDetailsModel p) {
    final rows = [
      ('Security Deposit', _money(p.securityDeposit)),
      ('Maintenance', _money(p.maintenanceCharges, perMonth: true)),
      ('Available From', _date(p.availableFrom)),
      ('Preferred Tenants', p.preferredTenants),
      ('Sharing', p.pgSharing),
      ('PG For', p.pgGender),
      ('Meals', p.pgMeals),
    ];
    return rows.where((e) => e.$2.isNotEmpty).toList();
  }

  Widget _section(String title, List<(String, String)> rows) {
    final shown = rows.where((e) => e.$2.trim().isNotEmpty).toList();
    if (shown.isEmpty) return const SizedBox();
    return SectionWidget(
      title: title,
      padding: EdgeInsets.zero,
      content: Column(
        children: [
          for (final (title, value) in shown) ...[
            _customRow(title: title, val: value),
            Divider(color: AppColors.hint, height: 35),
          ],
        ],
      ),
    );
  }

  static bool _isNonZero(String value) => (num.tryParse(value) ?? 1) != 0;

  /// "1705.00" becomes "1,705 sq.ft". Empty when not set.
  static String _area(String value) {
    final number = num.tryParse(value);
    if (number == null || number == 0) return '';
    return '${NumberFormat('#,##,##0.##', 'en_IN').format(number)} sq.ft';
  }

  static String _money(String value, {bool perMonth = false}) {
    final number = num.tryParse(value);
    if (number == null || number == 0) return '';
    return '${formatPrice(number, decimalDigits: 0)}${perMonth ? '/month' : ''}';
  }

  static String _date(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : DateFormat('d MMM yyyy').format(date);
  }
}

Row _customRow({required String title, required String val}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText.kText(title, size: 16, color: AppColors.subtitle),
      widthSpace10,
      Expanded(
        child: CustomText.kText(
          val,
          size: 16,
          weight: FontWeight.w700,
          align: TextAlign.right,
        ),
      ),
    ],
  );
}

extension Ordinal on int {
  String get ordinal {
    if (this % 100 >= 11 && this % 100 <= 13) {
      return '${this}th';
    }

    switch (this % 10) {
      case 1:
        return '${this}st';
      case 2:
        return '${this}nd';
      case 3:
        return '${this}rd';
      default:
        return '${this}th';
    }
  }
}
