import '../../../../../utils/app_imports.dart';
import '../plan_models.dart';

enum PlanState { available, current, pending }

/// One plan in the list: price, listings, features and the request button.
class PlanCard extends StatelessWidget {
  final SellerPlan plan;
  final PlanState state;
  final bool isPopular;
  final VoidCallback onTap;
  final VoidCallback onRequest;

  const PlanCard({
    super.key,
    required this.plan,
    required this.state,
    required this.onTap,
    required this.onRequest,
    this.isPopular = false,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = state == PlanState.current;
    final accent = isCurrent ? Colors.green.shade600 : AppColors.primary;
    final highlight = isPopular || isCurrent;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? accent : grey.shade200,
          width: highlight ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: black.withValues(alpha: .05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(accent),
                heightSpace12,
                _price(),
                heightSpace12,
                _listingsBox(),
                heightSpace12,
                for (final (label, isIncluded) in plan.featureList.take(5))
                  PlanFeatureRow(label: label, isIncluded: isIncluded),
                if (plan.featureList.length > 5)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: CustomText.kText(
                      '+ ${plan.featureList.length - 5} more  •  View details',
                      size: 13,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                heightSpace15,
                _button(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(Color accent) {
    final badge = switch (state) {
      PlanState.current => ('Current Plan', Colors.green.shade600),
      PlanState.pending => ('Request Pending', Colors.orange.shade700),
      PlanState.available => isPopular ? ('Most Popular', accent) : null,
    };

    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: plan.image.isNotEmpty
              ? AppNetworkImage(imgUrl: plan.image, fit: BoxFit.cover)
              : Icon(
                  plan.isFree
                      ? Icons.card_giftcard_rounded
                      : Icons.workspace_premium_rounded,
                  color: accent,
                ),
        ),
        widthSpace12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText.kText(
                plan.name,
                size: 18,
                weight: FontWeight.w700,
                family: CustomFonts.outfit,
                color: AppColors.secondary,
              ),
              if (plan.supportLevel.isNotEmpty)
                CustomText.kText(
                  '${plan.supportLevel} support',
                  size: 12,
                  color: AppColors.subtitle,
                ),
            ],
          ),
        ),
        if (badge != null) PlanBadge(text: badge.$1, color: badge.$2),
      ],
    );
  }

  Widget _price() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CustomText.kText(
              plan.priceText,
              size: 28,
              weight: FontWeight.w800,
              family: CustomFonts.outfit,
              color: AppColors.secondary,
            ),
            if (plan.periodSuffix.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 5, left: 2),
                child: CustomText.kText(
                  plan.periodSuffix,
                  size: 14,
                  color: AppColors.subtitle,
                ),
              ),
          ],
        ),
        CustomText.kText(
          plan.validityText,
          size: 12,
          color: AppColors.subtitle,
        ),
        if (plan.description.isNotEmpty) ...[
          heightSpace8,
          CustomText.kText(
            plan.description,
            size: 13,
            lines: 3,
            color: AppColors.subtitle,
          ),
        ],
      ],
    );
  }

  Widget _listingsBox() {
    return PlanListingsBox(plan: plan);
  }

  Widget _button() {
    return switch (state) {
      PlanState.current => CustomButton(
        height: 46,
        text: 'Your Current Plan',
        textSize: 15,
        color: Colors.green.shade50,
        textColor: Colors.green.shade700,
        border: Border.all(color: Colors.green.shade200),
        onTap: null,
      ),
      PlanState.pending => CustomButton(
        height: 46,
        text: 'Request Pending',
        textSize: 15,
        color: Colors.orange.shade50,
        textColor: Colors.orange.shade800,
        border: Border.all(color: Colors.orange.shade200),
        onTap: onRequest,
      ),
      PlanState.available => CustomButton(
        height: 46,
        text: plan.isFree ? 'Get Started Free' : 'Buy Now',
        textSize: 15,
        color: isPopular ? AppColors.primary : white,
        textColor: isPopular ? white : AppColors.primary,
        border: Border.all(color: AppColors.primary),
        onTap: onRequest,
      ),
    };
  }
}

/// The number of listings in a plan, with the paid / free split.
class PlanListingsBox extends StatelessWidget {
  final SellerPlan plan;

  const PlanListingsBox({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final split = [
      if (plan.paidListings > 0) '${plan.paidListings} paid',
      if (plan.freeListings > 0) '${plan.freeListings} free',
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.home_work_outlined, size: 20, color: AppColors.primary),
          widthSpace8,
          Expanded(
            child: CustomText.kText(
              plan.listingsText,
              size: 14,
              weight: FontWeight.w600,
              color: AppColors.secondary,
            ),
          ),
          if (split.length > 1)
            CustomText.kText(
              split.join(' + '),
              size: 12,
              color: AppColors.subtitle,
            ),
        ],
      ),
    );
  }
}

class PlanFeatureRow extends StatelessWidget {
  final String label;
  final bool isIncluded;

  const PlanFeatureRow({
    super.key,
    required this.label,
    required this.isIncluded,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isIncluded ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 18,
            color: isIncluded ? Colors.green.shade600 : grey.shade400,
          ),
          widthSpace8,
          Expanded(
            child: CustomText.kText(
              label,
              size: 13,
              lines: 2,
              color: isIncluded ? AppColors.secondary : grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class PlanBadge extends StatelessWidget {
  final String text;
  final Color color;

  const PlanBadge({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomText.kText(
        text,
        size: 11,
        weight: FontWeight.w700,
        color: color,
      ),
    );
  }
}

/// One plan request with its status, and a cancel button while pending.
class PlanOrderTile extends StatelessWidget {
  final PlanOrder order;
  final bool isCancelling;
  final VoidCallback onCancel;

  const PlanOrderTile({
    super.key,
    required this.order,
    required this.isCancelling,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      if (order.amount > 0)
        ('Amount', formatPrice(order.amount, decimalDigits: 0)),
      if (order.paymentMethod.isNotEmpty) ('Payment', order.paymentMethodLabel),
      if (order.paymentReference.isNotEmpty)
        ('Reference', order.paymentReference),
      if (order.createdAt.isNotEmpty)
        ('Requested on', planDate(order.createdAt)),
      if (order.paidAt.isNotEmpty) ('Paid on', planDate(order.paidAt)),
      if (order.expiresAt.isNotEmpty) ('Valid till', planDate(order.expiresAt)),
      if (order.note.isNotEmpty) ('Your note', order.note),
      if (order.adminNote.isNotEmpty) ('Admin note', order.adminNote),
    ];

    return AppContainer(
      margin: const EdgeInsets.only(bottom: 12),
      borderColor: grey.shade200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText.kText(
                      order.planName.isEmpty ? 'Plan' : order.planName,
                      size: 16,
                      weight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                    if (order.orderNo.isNotEmpty)
                      CustomText.kText(
                        'Order No: ${order.orderNo}',
                        size: 12,
                        color: AppColors.subtitle,
                      ),
                  ],
                ),
              ),
              PlanBadge(text: order.statusLabel, color: order.statusColor),
            ],
          ),
          if (rows.isNotEmpty) Divider(height: 20, color: grey.shade200),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 105,
                    child: CustomText.kText(
                      label,
                      size: 13,
                      color: AppColors.subtitle,
                    ),
                  ),
                  Expanded(
                    child: CustomText.kText(
                      value,
                      size: 13,
                      lines: 3,
                      weight: FontWeight.w500,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          if (order.isPending) ...[
            heightSpace8,
            CustomButton(
              height: 42,
              text: 'Cancel Request',
              textSize: 14,
              color: white,
              textColor: red,
              border: Border.all(color: red.withValues(alpha: .4)),
              showLoader: isCancelling.obs,
              loaderColor: red,
              onTap: isCancelling ? null : onCancel,
            ),
          ],
        ],
      ),
    );
  }
}
