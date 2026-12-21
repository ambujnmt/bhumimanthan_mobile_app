import 'package:bhumi_manthan/controllers/user_controller.dart';
import 'package:get/state_manager.dart';

class MenuScreenController extends GetxController {
  final user = UserController.user;

  Future<void> refreshData() async {
    user.value = UserController.user.value;
  }

  @override
  void onInit() {
    super.onInit();
    refreshData();
  }
}
