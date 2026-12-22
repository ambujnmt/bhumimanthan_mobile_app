import '../../../../utils/app_imports.dart';
import 'seller_plans_controller.dart';
import 'widgets/plan_widgets.dart';

/// Every plan request the seller has sent, newest first as the API sends it.
class PlanOrdersScreen extends StatelessWidget {
  const PlanOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final con = Get.find<SellerPlansController>();

    return Scaffold(
      appBar: CustomAppbar(title: 'My Plan Requests'),
      body: AppRefreshIndicator(
        onRefresh: con.refreshData,
        child: Obx(
          () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppDimentions.defaultScreenPadding,
              AppDimentions.defaultScreenPadding,
              AppDimentions.defaultScreenPadding,
              40,
            ),
            children: [
              if (con.orders.isEmpty)
                const NoDataAvailable(
                  isScrollable: false,
                  icon: Icons.receipt_long_outlined,
                  message: 'You have not requested any plan yet.',
                ),
              for (final order in con.orders)
                PlanOrderTile(
                  order: order,
                  isCancelling: con.cancelling.contains(order.id),
                  onCancel: () => con.cancelOrder(order),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
