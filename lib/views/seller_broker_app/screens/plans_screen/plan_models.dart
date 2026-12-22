import '../../../../utils/app_imports.dart';

String _str(dynamic value) => value == null ? '' : '$value'.trim();

num _num(dynamic value) => num.tryParse(_str(value)) ?? 0;

int? _int(dynamic value) => int.tryParse(_str(value));

bool _bool(dynamic value) => value == true || value == 1 || value == '1';

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : {};

/// Labels for the plan features, in the website's order.
const planFeatureLabels = {
  'property_photos_details': 'Property Photos & Details',
  'project_location_map': 'Project Location on Map',
  'contact_leads_dashboard': 'Contact Leads via Dashboard',
  'featured_search_results': 'Featured Listings in Search Results',
  'videos_brochure': 'Property Videos & Brochure',
  'homepage_banner_visibility': 'Top Banner Visibility on Homepage',
  'lead_contact_details': 'Lead Contact Details (Phone/Email)',
  'company_profile': 'Company Profile Page',
};

const planMarketingLabels = {
  'google_ads': 'Google Ads',
  'facebook': 'Facebook',
  'twitter': 'Twitter',
  'linkedin': 'LinkedIn',
};

class SellerPlan {
  final int id;
  final String name;
  final String slug;
  final String description;
  final String image;
  final num price;
  final String billingPeriod;
  final int paidListings;
  final int freeListings;
  final int totalListings;
  final Map<String, bool> features;
  final Map<String, bool> marketing;
  final bool extraChargesApply;
  final String supportLevel;

  const SellerPlan({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.image,
    required this.price,
    required this.billingPeriod,
    required this.paidListings,
    required this.freeListings,
    required this.totalListings,
    required this.features,
    required this.marketing,
    required this.extraChargesApply,
    required this.supportLevel,
  });

  factory SellerPlan.fromJson(Map<String, dynamic> json) {
    final marketing = _map(json['marketing_services']);
    final paid = _int(json['paid_listings']) ?? 0;
    final free = _int(json['free_listings']) ?? 0;
    return SellerPlan(
      id: _int(json['id']) ?? 0,
      name: _str(json['name']),
      slug: _str(json['slug']),
      description: _str(json['description']),
      image: _str(json['image']),
      price: _num(json['price']),
      billingPeriod: _str(json['billing_period']).toLowerCase(),
      paidListings: paid,
      freeListings: free,
      totalListings: _int(json['total_listings']) ?? paid + free,
      features: {
        for (final entry in _map(json['features']).entries)
          entry.key: _bool(entry.value),
      },
      marketing: {
        for (final key in planMarketingLabels.keys) key: _bool(marketing[key]),
      },
      extraChargesApply: _bool(marketing['extra_charges_apply']),
      supportLevel: _str(json['support_level']),
    );
  }

  bool get isFree => price <= 0 || billingPeriod == 'free';

  String get priceText =>
      isFree ? 'Free' : formatPrice(price, decimalDigits: 0);

  String get periodSuffix => switch (billingPeriod) {
    'month' => '/month',
    'year' => '/year',
    _ => '',
  };

  String get validityText => switch (billingPeriod) {
    'free' => 'Free Forever (No Expiry)',
    'month' => 'Valid for 1 Month',
    'year' => 'Valid for 1 Year',
    'one_time' => 'One-time Payment',
    _ => isFree ? 'Free Forever (No Expiry)' : firstCap(billingPeriod),
  };

  String get listingsText =>
      'List up to $totalListings '
      '${totalListings == 1 ? 'Property' : 'Properties'}';

  /// Every known feature, with unknown keys sent by the API at the end.
  List<(String, bool)> get featureList => [
    for (final MapEntry(:key, :value) in planFeatureLabels.entries)
      if (features.containsKey(key)) (value, features[key]!),
    for (final MapEntry(:key, :value) in features.entries)
      if (!planFeatureLabels.containsKey(key))
        (firstCap(key.replaceAll('_', ' ')), value),
  ];

  List<String> get marketingList => [
    for (final MapEntry(:key, :value) in planMarketingLabels.entries)
      if (marketing[key] == true) value,
  ];
}

class PlanOrder {
  final int id;
  final String orderNo;
  final int? planId;
  final String planName;
  final num amount;
  final String billingPeriod;
  final String status;
  final String paymentMethod;
  final String paymentReference;
  final String note;
  final String adminNote;
  final String createdAt;
  final String paidAt;
  final String startsAt;
  final String expiresAt;

  const PlanOrder({
    required this.id,
    required this.orderNo,
    required this.planId,
    required this.planName,
    required this.amount,
    required this.billingPeriod,
    required this.status,
    required this.paymentMethod,
    required this.paymentReference,
    required this.note,
    required this.adminNote,
    required this.createdAt,
    required this.paidAt,
    required this.startsAt,
    required this.expiresAt,
  });

  factory PlanOrder.fromJson(Map<String, dynamic> json) {
    final plan = _map(json['plan']);
    return PlanOrder(
      id: _int(json['id']) ?? 0,
      orderNo: _str(json['order_no']),
      planId: _int(json['plan_id']) ?? _int(plan['id']),
      planName: _str(json['plan_name']).isNotEmpty
          ? _str(json['plan_name'])
          : _str(plan['name']),
      amount: _num(json['amount'] ?? json['price'] ?? plan['price']),
      billingPeriod: _str(
        json['billing_period'] ?? plan['billing_period'],
      ).toLowerCase(),
      status: _str(json['status']).toLowerCase(),
      paymentMethod: _str(json['payment_method']),
      paymentReference: _str(json['payment_reference']),
      note: _str(json['note']),
      adminNote: _str(json['admin_note'] ?? json['cancel_note']),
      createdAt: _str(json['created_at']),
      paidAt: _str(json['paid_at']),
      startsAt: _str(json['starts_at']),
      expiresAt: _str(json['expires_at']),
    );
  }

  bool get isPending => status == 'pending';

  String get statusLabel => status.isEmpty ? '-' : firstCap(status);

  Color get statusColor => switch (status) {
    'pending' => Colors.orange.shade700,
    'paid' || 'active' || 'completed' => Colors.green.shade700,
    'cancelled' || 'canceled' || 'rejected' => red,
    _ => grey.shade600,
  };

  String get paymentMethodLabel =>
      planPaymentMethods
          .firstWhereOrNull((e) => e.value == paymentMethod)
          ?.label ??
      firstCap(paymentMethod.replaceAll('_', ' '));
}

/// The seller's current listing limit, from `listing_quota`.
class ListingQuota {
  final bool unlimited;
  final int? limit;
  final int used;
  final int? remaining;

  /// plan, promotional, default or offer.
  final String source;
  final int? planId;
  final String planName;
  final bool planExpired;
  final String planExpiresAt;
  final String promoNote;
  final String promoExpiresAt;

  const ListingQuota({
    required this.unlimited,
    required this.limit,
    required this.used,
    required this.remaining,
    required this.source,
    required this.planId,
    required this.planName,
    required this.planExpired,
    required this.planExpiresAt,
    required this.promoNote,
    required this.promoExpiresAt,
  });

  factory ListingQuota.fromJson(Map<String, dynamic> json) => ListingQuota(
    unlimited: _bool(json['unlimited']),
    limit: _int(json['limit']),
    used: _int(json['used']) ?? 0,
    remaining: _int(json['remaining']),
    source: _str(json['source']).toLowerCase(),
    planId: _int(json['plan_id']),
    planName: _str(json['plan_name']),
    planExpired: _bool(json['plan_expired']),
    planExpiresAt: _str(json['plan_expires_at']),
    promoNote: _str(json['promo_note'] ?? json['offer_title']),
    promoExpiresAt: _str(json['promo_expires_at'] ?? json['offer_ends_at']),
  );

  bool get isPlan => source == 'plan';

  /// The plan the seller is on, which the plan list marks as current.
  int? get activePlanId => isPlan && !planExpired ? planId : null;

  String get title {
    if (isPlan && planName.isNotEmpty) return planName;
    return switch (source) {
      'promotional' => 'Promotional Listings',
      'offer' => 'Festival Offer',
      _ => 'Free Listings',
    };
  }

  String get sourceLabel => switch (source) {
    'plan' => planExpired ? 'Plan expired' : 'Active plan',
    'promotional' => 'Promotional free listings',
    'offer' => 'Limited time offer',
    _ => 'Free listing rule',
  };

  /// Between 0 and 1, or null when the listings are unlimited.
  double? get usedFraction {
    if (unlimited || limit == null || limit! <= 0) return null;
    return (used / limit!).clamp(0, 1).toDouble();
  }

  bool get isLimitReached =>
      !unlimited && limit != null && (remaining ?? limit! - used) <= 0;
}

class PlanPaymentMethod {
  final String value;
  final String label;
  final String hint;
  final IconData icon;

  /// Label of the reference field, or null when there is none.
  final String? referenceLabel;

  const PlanPaymentMethod(
    this.value,
    this.label,
    this.hint,
    this.icon, [
    this.referenceLabel,
  ]);
}

const planPaymentMethods = [
  PlanPaymentMethod(
    'cash',
    'Cash',
    'Pay at our office',
    Icons.payments_outlined,
  ),
  PlanPaymentMethod(
    'upi',
    'UPI',
    'GPay / PhonePe / Paytm',
    Icons.qr_code_2_rounded,
    'UPI Transaction ID',
  ),
  PlanPaymentMethod(
    'bank_transfer',
    'Bank Transfer',
    'NEFT / IMPS / RTGS',
    Icons.account_balance_outlined,
    'Bank Reference / UTR No.',
  ),
  PlanPaymentMethod(
    'cheque',
    'Cheque',
    'Submit at our office',
    Icons.receipt_long_outlined,
    'Cheque No.',
  ),
];

/// Shows an API date as "12 Jan 2026", or the text as it came.
String planDate(String value) {
  final date = DateTime.tryParse(value);
  return date == null ? value : formatDateDMY(date.toLocal());
}
