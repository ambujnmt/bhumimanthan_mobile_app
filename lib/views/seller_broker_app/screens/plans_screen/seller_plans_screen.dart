import '../../../../utils/app_imports.dart';
import 'plan_models.dart';
import 'seller_plans_controller.dart';
import 'widgets/plan_request_sheet.dart';
import 'widgets/plan_widgets.dart';

/// The seller's current plan and limit, and the plans they can request.
class SellerPlansScreen extends StatefulWidget {
  const SellerPlansScreen({super.key});

  @override
  State<SellerPlansScreen> createState() => _SellerPlansScreenState();
}

class _SellerPlansScreenState extends State<SellerPlansScreen> {
  final _con = Get.put(SellerPlansController());
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'Plans', scrollController: _scrollController),
      body: Obx(
        () => _con.isLoading.value
            ? AppLoader.widget()
            : _con.errorMessage.value.isNotEmpty
            ? ApiErrorWidget(
                message: _con.errorMessage.value,
                onRetry: _con.load,
              )
            : AppRefreshIndicator(onRefresh: _con.refreshData, child: _body()),
      ),
    );
  }

  Widget _body() {
    final plans = _con.plans;
    // The middle plan is marked popular, like on the website.
    final popular = plans.length >= 3 ? plans.length ~/ 2 : -1;

    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppDimentions.defaultScreenPadding,
        AppDimentions.defaultScreenPadding,
        AppDimentions.defaultScreenPadding,
        40,
      ),
      children: [
        _sectionTitle(
          'My Plan',
          action: TextButton.icon(
            onPressed: () => Get.toNamed(SellerRoutes.planOrdersScreen),
            icon: Icon(
              Icons.receipt_long_outlined,
              size: 18,
              color: AppColors.primary,
            ),
            label: CustomText.kText(
              'My Requests'
              '${_con.orders.isEmpty ? '' : ' (${_con.orders.length})'}',
              size: 14,
              weight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        heightSpace10,
        _myPlanCard(),
        if (_con.pendingOrder case final order?) ...[
          heightSpace12,
          _pendingCard(order),
        ],
        heightSpace25,
        _sectionTitle(
          'Available Offers',
          subtitle:
              'Choose a plan and send a request. No online payment is '
              'needed.',
        ),
        heightSpace12,
        if (plans.isEmpty)
          const NoDataAvailable(
            isScrollable: false,
            icon: Icons.workspace_premium_outlined,
            message: 'Plans will be available soon.',
          ),
        for (final (i, plan) in plans.indexed)
          PlanCard(
            plan: plan,
            isPopular: i == popular,
            state: _stateOf(plan),
            onTap: () =>
                Get.toNamed(SellerRoutes.planDetailsScreen, arguments: plan),
            onRequest: () => showPlanRequestSheet(plan),
          ),
      ],
    );
  }

  PlanState _stateOf(SellerPlan plan) {
    if (plan.id == _con.currentPlanId) return PlanState.current;
    if (_con.pendingOrder?.planId == plan.id) return PlanState.pending;
    return PlanState.available;
  }

  Widget _sectionTitle(String title, {String? subtitle, Widget? action}) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText.kText(
                title,
                size: 19,
                weight: FontWeight.w700,
                family: CustomFonts.outfit,
                color: AppColors.secondary,
              ),
              if (subtitle != null)
                CustomText.kText(
                  subtitle,
                  size: 13,
                  lines: 2,
                  color: AppColors.subtitle,
                ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }

  Widget _myPlanCard() {
    final quota = _con.quota.value;
    final fraction = quota?.usedFraction;
    final isWarning =
        quota != null && (quota.planExpired || quota.isLimitReached);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.secondary,
            AppColors.secondary.withValues(alpha: .85),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: white.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: white,
                ),
              ),
              widthSpace12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText.kText(
                      quota?.title ?? 'No active plan',
                      size: 18,
                      weight: FontWeight.w700,
                      family: CustomFonts.outfit,
                      color: white,
                    ),
                    CustomText.kText(
                      quota?.sourceLabel ?? 'Choose a plan below',
                      size: 12,
                      color: white.withValues(alpha: .75),
                    ),
                  ],
                ),
              ),
              if (isWarning)
                PlanBadge(
                  text: quota.planExpired ? 'Expired' : 'Limit reached',
                  color: Colors.orange.shade300,
                ),
            ],
          ),
          if (quota != null) ...[
            heightSpace20,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomText.kText(
                  '${quota.used}',
                  size: 30,
                  weight: FontWeight.w800,
                  family: CustomFonts.outfit,
                  color: white,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                  child: CustomText.kText(
                    quota.unlimited
                        ? 'listings used  •  Unlimited'
                        : '/ ${quota.limit ?? '-'} listings used',
                    size: 14,
                    color: white.withValues(alpha: .8),
                  ),
                ),
              ],
            ),
            if (fraction != null) ...[
              heightSpace8,
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 7,
                  color: fraction >= 1
                      ? Colors.orange.shade300
                      : AppColors.primary,
                  backgroundColor: white.withValues(alpha: .2),
                ),
              ),
              heightSpace6,
              CustomText.kText(
                quota.isLimitReached
                    ? 'No listings left. Choose a plan to add more.'
                    : '${quota.remaining ?? (quota.limit! - quota.used)} '
                          'listings left',
                size: 12,
                color: white.withValues(alpha: .8),
              ),
            ],
            ..._quotaDates(quota),
          ],
        ],
      ),
    );
  }

  List<Widget> _quotaDates(ListingQuota quota) {
    final rows = [
      if (quota.isPlan && quota.planExpiresAt.isNotEmpty)
        (
          Icons.event_outlined,
          '${quota.planExpired ? 'Expired on' : 'Valid till'} '
              '${planDate(quota.planExpiresAt)}',
        ),
      if (quota.promoNote.isNotEmpty)
        (Icons.local_offer_outlined, quota.promoNote),
      if (!quota.isPlan && quota.promoExpiresAt.isNotEmpty)
        (
          Icons.timer_outlined,
          'Offer ends on ${planDate(quota.promoExpiresAt)}',
        ),
    ];
    if (rows.isEmpty) return [];
    return [
      Divider(height: 24, color: white.withValues(alpha: .2)),
      for (final (icon, text) in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(icon, size: 16, color: white.withValues(alpha: .8)),
              widthSpace8,
              Expanded(
                child: CustomText.kText(
                  text,
                  size: 13,
                  lines: 2,
                  color: white.withValues(alpha: .9),
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _pendingCard(PlanOrder order) {
    return AppContainer(
      color: Colors.orange.shade50,
      borderColor: Colors.orange.shade200,
      child: Row(
        children: [
          Icon(Icons.hourglass_top_rounded, color: Colors.orange.shade800),
          widthSpace12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText.kText(
                  'Request pending: ${order.planName}',
                  size: 14,
                  weight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
                CustomText.kText(
                  'Order No: ${order.orderNo}. Your plan becomes active once '
                  'the payment is confirmed.',
                  size: 12,
                  lines: 3,
                  color: AppColors.subtitle,
                ),
              ],
            ),
          ),
          widthSpace8,
          TextButton(
            onPressed: () => Get.toNamed(SellerRoutes.planOrdersScreen),
            child: CustomText.kText(
              'View',
              size: 14,
              weight: FontWeight.w700,
              color: Colors.orange.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
