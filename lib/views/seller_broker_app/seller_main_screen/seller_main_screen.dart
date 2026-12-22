import 'package:bhumi_manthan/views/seller_broker_app/seller_main_screen/seller_main_screen_controller.dart';

import '../../../utils/app_imports.dart';
import 'widgets/seller_pending_screen.dart';

class SellerMainScreen extends StatefulWidget {
  const SellerMainScreen({super.key});

  @override
  State<SellerMainScreen> createState() => _SellerMainScreenState();
}

class _SellerMainScreenState extends State<SellerMainScreen> {
  final _con = Get.put(SellerMainScreenController());
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _con.timer != null,
      onPopInvokedWithResult: (didPop, result) => _con.onBackPressed(),
      // Until the admin assigns a role, the dashboard stays locked.
      child: Obx(() {
        final user = UserController.user.value;
        if (user != null && !user.hasDashboardAccess) {
          return SellerPendingScreen(user: user);
        }
        return _dashboard();
      }),
    );
  }

  Widget _dashboard() {
    return SafeArea(
      top: false,
      child: Scaffold(
        body: PageView(
          controller: _con.pageController,
          physics: NeverScrollableScrollPhysics(),
          children: _con.tabs
              .map((tab) => (tab['screen'] as Widget?) ?? SizedBox())
              .toList(),
        ),
        bottomNavigationBar: IntrinsicHeight(
          child: Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: grey[300]!, width: 1.5)),
            ),
            child: Row(
              children: List.generate(
                _con.tabs.length,
                (i) => Expanded(
                  child: InkWell(
                    onTap: () => _con.setCurrentIndex(i),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: AppDimentions.screenPaddingS,
                      ),
                      child: Obx(() {
                        final e = _con.tabs[i];
                        final isActive = i == _con.currentIndex.value;
                        return Column(
                          children: [
                            Image.asset(
                              height: 22,
                              width: 22,
                              e['icon']!,
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.subtitle,
                            ),
                            heightSpace5,
                            CustomText.kText(
                              e['title']!,
                              size: 11,
                              lines: 1,
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.subtitle,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
