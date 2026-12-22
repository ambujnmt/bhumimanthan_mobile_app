import 'package:bhumi_manthan/helpers/app_dialog.dart';
import '../../../../utils/app_imports.dart';
import 'plan_models.dart';

/// Plans the seller can request, and their own plan requests and limit.
/// No payment is taken in the app: a request is sent, and the team activates
/// the plan once the payment is confirmed, like on the website.
class SellerPlansController extends GetxController {
  final _api = ApiServices();

  final plans = <SellerPlan>[].obs;
  final orders = <PlanOrder>[].obs;
  final quota = Rxn<ListingQuota>();

  final isLoading = true.obs;
  final errorMessage = ''.obs;

  /// Ids of the orders being cancelled.
  final cancelling = <int>{}.obs;

  PlanOrder? get pendingOrder => orders.firstWhereOrNull((e) => e.isPending);

  int? get currentPlanId => quota.value?.activePlanId;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading(true);
    errorMessage('');
    await refreshData();
    isLoading(false);
  }

  Future<void> refreshData() async {
    final results = await Future.wait([
      _api.get('/plans', skipLocation: true),
      _api.get('/plan-orders/my', skipLocation: true),
    ]);
    final plansData = _dataOf(results[0]);
    final ordersData = _dataOf(results[1]);
    if (plansData == null || ordersData == null) {
      // Keeps the old data on a failed pull to refresh.
      if (plans.isEmpty) {
        errorMessage(getErrorMessageFromRes(results[0].data));
      } else {
        AppToast.error('Unable to refresh plans.');
      }
      return;
    }
    errorMessage('');
    plans.assignAll(
      JsonParser.parseList(plansData['plans'], SellerPlan.fromJson),
    );
    _setOrders(ordersData);
  }

  void _setOrders(Map data) {
    final list = data['orders'] is List
        ? data['orders']
        : data['orders'] is Map
        ? data['orders']['data']
        : null;
    orders.assignAll(JsonParser.parseList(list, PlanOrder.fromJson));
    final limit = data['listing_quota'];
    quota.value = limit is Map
        ? ListingQuota.fromJson(Map<String, dynamic>.from(limit))
        : null;
  }

  Future<void> _refreshOrders() async {
    final data = _dataOf(await _api.get('/plan-orders/my', skipLocation: true));
    if (data != null) _setOrders(data);
    // The new limit is also shown on the dashboard and forms.
    UserController.getUser();
  }

  Map? _dataOf(ApiRes res) {
    if (!res.success || res.data is! Map || res.data['status'] == false) {
      return null;
    }
    final data = res.data['data'];
    return data is Map ? data : null;
  }

  /// Fetches the latest details of one plan, by slug or id.
  Future<SellerPlan?> getPlan(String slugOrId) async {
    final data = _dataOf(
      await _api.get('/plans/$slugOrId', skipLocation: true),
    );
    final plan = data?['plan'] ?? data;
    return plan is Map
        ? SellerPlan.fromJson(Map<String, dynamic>.from(plan))
        : null;
  }

  /// The message shown when [plan] cannot be requested now, else null.
  String? blockReason(SellerPlan plan) {
    if (plan.id == currentPlanId) return 'This is your current plan.';
    final pending = pendingOrder;
    if (pending == null) return null;
    return pending.planId == plan.id
        ? 'Your request for this plan is pending.'
        : 'You already have a pending request (${pending.orderNo}). '
              'Cancel it first to choose another plan.';
  }

  /// Sends the plan request. Returns the server's response data, or throws
  /// the error message.
  Future<Map> requestPlan(
    SellerPlan plan, {
    String? paymentMethod,
    String? paymentReference,
    String? note,
  }) async {
    final res = await _api.post(
      '/plan-orders',
      payload: {
        'plan_id': plan.id,
        if (!plan.isFree) ...{
          'payment_method': ?paymentMethod,
          if (paymentReference?.isNotEmpty ?? false)
            'payment_reference': paymentReference,
          if (note?.isNotEmpty ?? false) 'note': note,
        },
      },
      skipLocation: true,
    );
    final data = res.data;
    if (!res.success || data is! Map || data['status'] == false) {
      throw res.code == 429
          ? 'Too many requests. Please try again in a minute.'
          : getErrorMessageFromRes(data);
    }
    await _refreshOrders();
    return data;
  }

  Future<void> cancelOrder(PlanOrder order) async {
    final isSure = await AppDialog.confirm(
      title: 'Cancel Request',
      message:
          'Cancel your request ${order.orderNo} for ${order.planName}? You '
          'can send a new request later.',
      confirmText: 'Yes, Cancel',
      cancelText: 'No',
      positiveButtonColor: red,
    );
    if (!isSure || cancelling.contains(order.id)) return;

    cancelling.add(order.id);
    final res = await _api.post(
      '/plan-orders/cancel/${order.id}',
      skipLocation: true,
    );
    cancelling.remove(order.id);
    if (!res.success || res.data is! Map || res.data['status'] == false) {
      AppToast.error(getErrorMessageFromRes(res.data));
      return;
    }
    AppToast.success(
      res.data['message']?.toString() ?? 'Plan request cancelled.',
    );
    await _refreshOrders();
  }
}
