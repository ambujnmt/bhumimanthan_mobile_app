import 'dart:convert';

import 'package:html/parser.dart' as html_parser;

/// Field list and per-property-type rules of the "Add Property" form.
/// These mirror the website's seller panel form, so keep both in sync.

/// `number` takes whole numbers only, `amount` also takes decimals.
enum ApFieldType { text, number, amount, phone, select, date, multiline }

class ApField {
  final String name;
  final String label;
  final ApFieldType type;
  final List<String> options;
  final String hint;
  final bool isRequired;

  const ApField(
    this.name,
    this.label, {
    this.type = ApFieldType.text,
    this.options = const [],
    this.hint = '',
    this.isRequired = false,
  });
}

class ApSection {
  final String title;
  final List<ApField> fields;

  const ApSection(this.title, this.fields);
}

const apBasicSection = 'Basic Property Information';
const apLocationSection = 'Location Details';
const apAgentSection = 'Agent Details';

const List<ApSection> apSections = [
  ApSection(apBasicSection, [
    ApField(
      'title',
      'Property Title',
      isRequired: true,
      hint: '3 BHK Luxury Apartment',
    ),
    // Options of listing_type and status come from the rules.
    ApField(
      'listing_type',
      'Listing Type',
      type: ApFieldType.select,
      isRequired: true,
    ),
    ApField('configuration', 'Configuration', hint: '3 BHK'),
    ApField('status', 'Property Status', type: ApFieldType.select),
    ApField('project', 'Project Name', hint: 'ABC Heights'),
    ApField(
      'description',
      'Description',
      type: ApFieldType.multiline,
      hint: 'Enter property description',
    ),
  ]),
  ApSection('Pricing and Area', [
    ApField(
      'price',
      'Price (₹)',
      type: ApFieldType.amount,
      isRequired: true,
      hint: '8500000',
    ),
    ApField(
      'price_per_sqft',
      'Price per Sq. Ft. (₹)',
      type: ApFieldType.amount,
      hint: '7500',
    ),
    ApField(
      'super_area',
      'Super Area (sq. ft.)',
      type: ApFieldType.amount,
      hint: '1250',
    ),
    ApField(
      'carpet_area',
      'Carpet Area (sq. ft.)',
      type: ApFieldType.amount,
      hint: '1000',
    ),
    ApField(
      'plot_area',
      'Plot Area (sq. ft.)',
      type: ApFieldType.amount,
      hint: '2400',
    ),
    ApField(
      'security_deposit',
      'Security Deposit (₹)',
      type: ApFieldType.amount,
      hint: '50000',
    ),
    ApField(
      'maintenance_charges',
      'Maintenance (₹ / month)',
      type: ApFieldType.amount,
      hint: '3000',
    ),
    ApField(
      'available_from',
      'Available From',
      type: ApFieldType.date,
      hint: 'Select date',
    ),
  ]),
  ApSection('Property Details', [
    ApField('bedrooms', 'Bedrooms', type: ApFieldType.number, hint: '3'),
    ApField('bathrooms', 'Bathrooms', type: ApFieldType.number, hint: '2'),
    ApField('balconies', 'Balconies', type: ApFieldType.number, hint: '1'),
    ApField('parking', 'Parking', hint: '1 Covered'),
    ApField('floor', 'Floor Number', type: ApFieldType.number, hint: '7'),
    ApField(
      'total_floors',
      'Total Floors',
      type: ApFieldType.number,
      hint: '20',
    ),
    ApField(
      'facing',
      'Facing',
      type: ApFieldType.select,
      options: [
        'East',
        'West',
        'North',
        'South',
        'North-East',
        'North-West',
        'South-East',
        'South-West',
      ],
    ),
    ApField(
      'furnishing',
      'Furnishing',
      type: ApFieldType.select,
      options: ['Furnished', 'Semi Furnished', 'Unfurnished'],
    ),
    ApField(
      'age_of_property',
      'Age of Property',
      type: ApFieldType.select,
      options: [
        'New Construction',
        '0-1 Years',
        '1-5 Years',
        '5-10 Years',
        '10+ Years',
      ],
    ),
    ApField(
      'ownership',
      'Ownership',
      type: ApFieldType.select,
      options: [
        'Freehold',
        'Leasehold',
        'Co-operative Society',
        'Power of Attorney',
      ],
    ),
    ApField(
      'preferred_tenants',
      'Preferred Tenants',
      type: ApFieldType.select,
      options: ['Any', 'Family', 'Bachelors', 'Company', 'Students'],
    ),
    ApField(
      'pg_sharing',
      'Sharing Type',
      type: ApFieldType.select,
      options: ['Single', 'Double', 'Triple', 'Four or More'],
    ),
    ApField(
      'pg_gender',
      'PG For',
      type: ApFieldType.select,
      options: ['Boys', 'Girls', 'Co-living'],
    ),
    ApField(
      'pg_meals',
      'Meals',
      type: ApFieldType.select,
      options: ['Included', 'Not Included', 'Optional'],
    ),
  ]),
  // State, city, locality and RERA are custom widgets on the screen.
  ApSection(apLocationSection, []),
  ApSection(apAgentSection, [
    ApField('agent_name', 'Agent Name', hint: 'Rahul Sharma'),
    ApField(
      'agent_type',
      'Agent Type',
      type: ApFieldType.select,
      options: ['Broker', 'Owner', 'Builder', 'Agent'],
    ),
    ApField('agent_experience', 'Experience', hint: '8 Years'),
    ApField(
      'agent_phone',
      'Agent Phone',
      type: ApFieldType.phone,
      hint: '9876543210',
    ),
  ]),
];

/// Extra location fields that the website shows only while editing.
const apEditLocationFields = [
  ApField('rapid_metro_distance', 'Rapid Metro Distance', hint: '1.2 km'),
  ApField('school_distance', 'School Distance', hint: '500 m'),
  ApField('hospital_distance', 'Hospital Distance', hint: '2 km'),
];

/// Fields that appear only for some property types / listing types.
const _conditionalFields = {
  'configuration',
  'price_per_sqft',
  'super_area',
  'carpet_area',
  'plot_area',
  'bedrooms',
  'bathrooms',
  'balconies',
  'parking',
  'floor',
  'total_floors',
  'facing',
  'furnishing',
  'age_of_property',
  'ownership',
  'security_deposit',
  'maintenance_charges',
  'available_from',
  'preferred_tenants',
  'pg_sharing',
  'pg_gender',
  'pg_meals',
};

/// Conditional fields that stay hidden until a property type is selected.
const _hiddenWithoutKind = {
  'carpet_area',
  'plot_area',
  'security_deposit',
  'maintenance_charges',
  'available_from',
  'preferred_tenants',
  'pg_sharing',
  'pg_gender',
  'pg_meals',
};

class _KindRule {
  final Set<String> visible;
  final Set<String> mandatory;
  final Map<String, String> labels;

  const _KindRule(this.visible, this.mandatory, [this.labels = const {}]);
}

const Map<String, _KindRule> _kindRules = {
  'flat': _KindRule(
    {
      'configuration',
      'super_area',
      'carpet_area',
      'bedrooms',
      'bathrooms',
      'balconies',
      'parking',
      'floor',
      'total_floors',
      'facing',
      'furnishing',
      'age_of_property',
    },
    {
      'super_area',
      'bedrooms',
      'bathrooms',
      'floor',
      'total_floors',
      'furnishing',
    },
  ),
  'independent': _KindRule(
    {
      'configuration',
      'super_area',
      'carpet_area',
      'plot_area',
      'bedrooms',
      'bathrooms',
      'balconies',
      'parking',
      'total_floors',
      'facing',
      'furnishing',
      'age_of_property',
    },
    {'super_area', 'plot_area', 'bedrooms', 'bathrooms', 'furnishing'},
    {
      'super_area': 'Built-up Area (sq. ft.)',
      'total_floors': 'Floors in the House',
    },
  ),
  'plot': _KindRule({'plot_area', 'facing'}, {'plot_area'}, {
    'facing': 'Plot Facing',
  }),
  'office': _KindRule(
    {
      'super_area',
      'carpet_area',
      'bathrooms',
      'parking',
      'floor',
      'total_floors',
      'facing',
      'furnishing',
      'age_of_property',
    },
    {'super_area', 'floor', 'furnishing'},
    {'bathrooms': 'Washrooms', 'furnishing': 'Furnishing / Fit-out'},
  ),
  'shop': _KindRule(
    {
      'super_area',
      'carpet_area',
      'bathrooms',
      'parking',
      'floor',
      'total_floors',
      'facing',
      'furnishing',
      'age_of_property',
    },
    {'super_area', 'floor'},
    {'bathrooms': 'Washrooms', 'floor': 'Floor (0 = Ground)'},
  ),
  'warehouse': _KindRule(
    {
      'super_area',
      'plot_area',
      'bathrooms',
      'parking',
      'facing',
      'age_of_property',
    },
    {'super_area'},
    {'super_area': 'Covered Area (sq. ft.)', 'bathrooms': 'Washrooms'},
  ),
  'pg': _KindRule(
    {
      'bedrooms',
      'bathrooms',
      'floor',
      'total_floors',
      'parking',
      'furnishing',
      'pg_sharing',
      'pg_gender',
      'pg_meals',
    },
    {'bedrooms', 'furnishing', 'pg_sharing', 'pg_gender', 'pg_meals'},
    {'bedrooms': 'Total Rooms'},
  ),
};

String? _kindOf(String categorySlug, String subSlug) {
  switch (subSlug) {
    case '':
      return null;
    case 'apartment':
    case 'flats':
      return 'flat';
    case 'villa':
    case 'house':
    case 'houses':
    case 'farmhouse':
      return 'independent';
    case 'plot':
    case 'land':
      return 'plot';
    case 'office':
      return 'office';
    case 'shop':
    case 'shops':
    case 'showroom':
      return 'shop';
    case 'warehouse':
      return 'warehouse';
    case 'pg':
      return 'pg';
  }
  return categorySlug == 'commercial' ? 'office' : 'flat';
}

class PropertyFormRules {
  /// Null until a property type is selected.
  final String? kind;
  final String listingType;
  final List<String> listingOptions;
  final List<String> statusOptions;
  final Set<String> _visible;
  final Set<String> _mandatory;
  final Map<String, String> _labels;

  const PropertyFormRules._({
    required this.kind,
    required this.listingType,
    required this.listingOptions,
    required this.statusOptions,
    required this._visible,
    required this._mandatory,
    required this._labels,
  });

  factory PropertyFormRules.resolve({
    String categorySlug = '',
    String subSlug = '',
    String listingType = 'Sale',
  }) {
    final kind = _kindOf(categorySlug, subSlug);

    final List<String> listingOptions;
    if (kind == 'pg') {
      listingOptions = const ['Rent'];
    } else if (categorySlug == 'rental') {
      listingOptions = kind == 'office' || kind == 'shop'
          ? const ['Rent', 'Lease']
          : const ['Rent'];
    } else {
      listingOptions = const ['Sale', 'Rent', 'Lease'];
    }

    final listing = listingOptions.contains(listingType)
        ? listingType
        : listingOptions.first;
    final isSale = listing == 'Sale';

    if (kind == null) {
      return PropertyFormRules._(
        kind: null,
        listingType: listing,
        listingOptions: listingOptions,
        statusOptions: const [
          'Ready to Move',
          'Under Construction',
          'Upcoming',
        ],
        visible: _conditionalFields.difference(_hiddenWithoutKind),
        mandatory: const {},
        labels: const {},
      );
    }

    final rule = _kindRules[kind]!;
    final visible = {...rule.visible};
    final mandatory = {...rule.mandatory};

    if (isSale) {
      visible.addAll(['price_per_sqft', 'ownership']);
    } else {
      visible.addAll(['security_deposit', 'available_from']);
      mandatory.addAll(['security_deposit', 'available_from']);
      if (kind != 'plot') visible.add('maintenance_charges');
      if (const ['flat', 'independent', 'pg'].contains(kind)) {
        visible.add('preferred_tenants');
      }
      visible.remove('age_of_property');
    }

    final List<String> statusOptions;
    if (!isSale) {
      statusOptions = const ['Ready to Move', 'Available Soon'];
    } else if (kind == 'plot') {
      statusOptions = const [
        'Ready to Register',
        'Under Development',
        'Upcoming',
      ];
    } else {
      statusOptions = const ['Ready to Move', 'Under Construction', 'Upcoming'];
    }

    return PropertyFormRules._(
      kind: kind,
      listingType: listing,
      listingOptions: listingOptions,
      statusOptions: statusOptions,
      visible: visible,
      mandatory: mandatory,
      labels: {
        ...rule.labels,
        'price': isSale
            ? 'Price (₹)'
            : listing == 'Lease'
            ? 'Lease Amount (₹)'
            : 'Monthly Rent (₹)',
      },
    );
  }

  bool isVisible(String name) =>
      !_conditionalFields.contains(name) || _visible.contains(name);

  bool isRequired(ApField field) => _conditionalFields.contains(field.name)
      ? _mandatory.contains(field.name)
      : field.isRequired;

  String labelFor(ApField field) => _labels[field.name] ?? field.label;

  List<String> optionsFor(ApField field) => switch (field.name) {
    'listing_type' => listingOptions,
    'status' => statusOptions,
    _ => field.options,
  };
}

/// Capital letters, digits and / - . space only.
String sanitizeRera(String value) {
  final cleaned = value
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9/\-. ]'), '')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .trimLeft();
  return cleaned.length > 60 ? cleaned.substring(0, 60) : cleaned;
}

/// Empty string when valid. RERA number is optional.
String reraError(String value) {
  final rera = value.trim();
  if (rera.isEmpty) return '';
  if (rera.length < 5) {
    return 'RERA number is too short (at least 5 characters).';
  }
  if (!RegExp(r'^[A-Z0-9]+(?:[/\-. ][A-Z0-9]+)*$').hasMatch(rera)) {
    return 'Use / - . or a space only between letters and numbers.';
  }
  if (!RegExp('[A-Z]').hasMatch(rera) || !RegExp('[0-9]').hasMatch(rera)) {
    return 'RERA number must have both letters and numbers.';
  }
  return '';
}

String slugify(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// The backend stores descriptions as HTML (the website uses a rich editor).
String descriptionToHtml(String text) => text
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .map(
      (line) =>
          '<p>${const HtmlEscape(HtmlEscapeMode.element).convert(line)}</p>',
    )
    .join();

/// Plain text of a saved description, one line per paragraph.
String descriptionToText(String html) {
  final withBreaks = html.replaceAllMapped(
    RegExp(r'<br\s*/?>|</(?:p|div|li|h[1-6])>', caseSensitive: false),
    (match) => '${match[0]}\n',
  );
  return (html_parser.parseFragment(withBreaks).text ?? '')
      .replaceAll('\u00a0', ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// "15000.00" from the API becomes "15000"; real decimals are kept.
String trimDecimals(String value) =>
    value.contains('.') ? value.replaceFirst(RegExp(r'\.?0+$'), '') : value;
