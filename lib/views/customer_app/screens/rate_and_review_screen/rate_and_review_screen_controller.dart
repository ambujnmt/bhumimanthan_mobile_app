import '../../../../utils/app_imports.dart';
import '../broker_seller_details_screen/broker_seller_details_screen_controller.dart';

class RateAndReviewScreenController extends GetxController {
  final String agentKey;
  final int? rate;
  final String? comment;
  RateAndReviewScreenController({
    required this.agentKey,
    this.rate,
    this.comment,
  });

  final rating = 0.obs;

  final _api = ApiServices();

  final reviewController = TextEditingController();

  // final selectedFiles = <File>[].obs;

  Future<void> onSubmitted() async {
    if (rating.value < 1) {
      AppToast.error('Please select rating');
      return;
    }

    closeKeyboard();

    AppLoader.show();
    bool success = false;

    success = await _newReview();

    await AppLoader.close();

    if (!success) return;

    findController<BrokerSellerDetailsScreenController>()?.refreshData();
    Get.until(
      (route) => route.settings.name == AppRoutes.brokerSellerDetailsScreen,
    );
    AppToast.success('Submitted sucessfully.');
  }

  Future<bool> _newReview() async {
    final res = await _api.post(
      '/agents/$agentKey/review',
      payload: {
        "rating": rating.value.toString(),
        "review": reviewController.text,
      },

      showErrorToast: true,
    );
    return res.success;
  }

  Future<void> refreshData() async {}

  @override
  void onInit() {
    super.onInit();
    rating.value = rate ?? 0;
    reviewController.text = comment ?? '';
    refreshData();
  }
}
