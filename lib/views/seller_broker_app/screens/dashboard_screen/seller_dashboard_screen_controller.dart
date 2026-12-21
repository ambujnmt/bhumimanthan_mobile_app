import '../../../../utils/app_imports.dart';
import '../../models/dashboard_model.dart';

class SellerDashboardController extends GetxController {
  final _api = ApiServices();

  final dashboard = Rxn<SellerDashboardModel>();
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedYear = 0.obs;

  @override
  void onInit() {
    super.onInit();
    getDashboard();
  }

  Future<void> getDashboard({int? year}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final res = await _api.get('/admin/dashboard');

      if (!res.success) {
        errorMessage.value = 'Unable to load dashboard.';
        return;
      }

      // Adjust this if your API response has a different wrapper.
      final raw = res.data['data'] ?? res.data;

      if (raw is! Map) {
        errorMessage.value = 'Invalid dashboard response.';
        return;
      }

      final parsed = SellerDashboardModel.fromJson(
        Map<String, dynamic>.from(raw),
      );

      dashboard.value = parsed;
      selectedYear.value = parsed.year;
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void changeYear(int? year) {
    if (year == null || year == selectedYear.value) return;
    selectedYear.value = year;
    getDashboard(year: year);
  }
}
