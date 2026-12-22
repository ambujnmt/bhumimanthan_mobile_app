import '../../../../utils/app_imports.dart';
import 'plan_models.dart';
import 'seller_plans_controller.dart';
import 'widgets/plan_request_sheet.dart';
import 'widgets/plan_widgets.dart';

/// All the details of one plan. The [SellerPlan] from the list is passed as
/// route argument and shown at once, then replaced by the latest details.
class PlanDetailsScreen extends StatefulWidget {
  const PlanDetailsScreen({super.key});

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  final _con = Get.find<SellerPlansController>();
  late SellerPlan _plan = Get.arguments as SellerPlan;
  bool _isRefreshing = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final plan = await _con.getPlan(
      _plan.slug.isNotEmpty ? _plan.slug : '${_plan.id}',
    );
    if (!mounted) return;
    setState(() {
      if (plan != null) _plan = plan;
      _isRefreshing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: _plan.name),
      body: AppRefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
          children: [
            if (_isRefreshing) ...[
              LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primary,
                backgroundColor: AppColors.primary.withValues(alpha: .1),
              ),
              heightSpace10,
            ],
            _header(),
            heightSpace15,
            _card('Features', [
              for (final (label, isIncluded) in _plan.featureList)
                PlanFeatureRow(label: label, isIncluded: isIncluded),
              if (_plan.featureList.isEmpty)
                CustomText.kText(
                  'No features listed.',
                  size: 13,
                  color: AppColors.subtitle,
                ),
            ]),
            _card('Digital Marketing Services', [
              if (_plan.marketingList.isEmpty)
                CustomText.kText(
                  'Not included in this plan.',
                  size: 13,
                  color: AppColors.subtitle,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in _plan.marketingList)
                      Chip(
                        avatar: Icon(
                          Icons.campaign_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        label: CustomText.kText(name, size: 13),
                        backgroundColor: AppColors.primary.withValues(
                          alpha: .06,
                        ),
                        side: BorderSide.none,
                      ),
                  ],
                ),
              if (_plan.extraChargesApply) ...[
                heightSpace8,
                CustomText.kText(
                  '+ Extra charges apply',
                  size: 12,
                  color: AppColors.subtitle,
                ),
              ],
            ]),
            if (_plan.supportLevel.isNotEmpty)
              _card('Customer Support', [
                Row(
                  children: [
                    Icon(Icons.support_agent_rounded, color: AppColors.primary),
                    widthSpace8,
                    CustomText.kText(
                      _plan.supportLevel,
                      size: 15,
                      weight: FontWeight.w600,
                    ),
                  ],
                ),
              ]),
            heightSpace20,
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavContainer(
        child: Obx(() => _button()),
      ),
    );
  }

  Widget _header() {
    return AppContainer(
      borderColor: grey.shade200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_plan.image.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AppNetworkImage(
                imgUrl: _plan.image,
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
            heightSpace12,
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomText.kText(
                _plan.priceText,
                size: 30,
                weight: FontWeight.w800,
                family: CustomFonts.outfit,
                color: AppColors.secondary,
              ),
              if (_plan.periodSuffix.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 2),
                  child: CustomText.kText(
                    _plan.periodSuffix,
                    size: 15,
                    color: AppColors.subtitle,
                  ),
                ),
            ],
          ),
          CustomText.kText(
            _plan.validityText,
            size: 13,
            color: AppColors.subtitle,
          ),
          if (_plan.description.isNotEmpty) ...[
            heightSpace10,
            CustomText.kText(
              _plan.description,
              size: 14,
              lines: null,
              color: AppColors.secondary,
            ),
          ],
          heightSpace12,
          PlanListingsBox(plan: _plan),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return AppContainer(
      margin: const EdgeInsets.only(bottom: 15),
      borderColor: grey.shade200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText.kText(
            title,
            size: 16,
            weight: FontWeight.w700,
            color: AppColors.secondary,
          ),
          Divider(height: 20, color: grey.shade200),
          ...children,
        ],
      ),
    );
  }

  Widget _button() {
    if (_plan.id == _con.currentPlanId) {
      return CustomButton(
        text: 'Your Current Plan',
        color: Colors.green.shade50,
        textColor: Colors.green.shade700,
        border: Border.all(color: Colors.green.shade200),
        onTap: null,
      );
    }
    if (_con.pendingOrder?.planId == _plan.id) {
      return CustomButton(
        text: 'Request Pending  •  View',
        color: Colors.orange.shade50,
        textColor: Colors.orange.shade800,
        border: Border.all(color: Colors.orange.shade200),
        onTap: () => Get.toNamed(SellerRoutes.planOrdersScreen),
      );
    }
    return CustomButton(
      text: _plan.isFree
          ? 'Get Started Free'
          : 'Buy Now  •  ${_plan.priceText}${_plan.periodSuffix}',
      onTap: () => showPlanRequestSheet(_plan),
    );
  }
}
