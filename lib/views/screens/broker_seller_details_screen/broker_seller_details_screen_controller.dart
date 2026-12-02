import 'package:bhumi_manthan/utils/app_imports.dart';

import '../../../models/agent_data_model.dart';

class BrokerSellerDetailsScreenController extends GetxController {
  String? agentKey;

  final isLoading = false.obs;

  final data = Rxn<AgentDataModel>();

  final agentNumber = Rxn<String>();

  Future<void> _getData() async {
    final res = await ApiServices().get('/agents/$agentKey');
    if (!res.success) return;
    data.value = JsonParser.tryParse(
      res.data['data'],
      (json) => AgentDataModel.fromJson(json),
    );
  }

  Future<void> refreshData() async {
    isLoading(true);
    await _getData();
    isLoading(false);
  }

  @override
  void onInit() {
    super.onInit();
    agentKey = Get.arguments?['id']?.toString();
    if (agentKey == null) return;
    refreshData();
  }
}
