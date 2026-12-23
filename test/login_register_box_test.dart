import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/menu_screen/widgets/login_register_box.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (label, route, type) in [
    ('Buyer', AppRoutes.loginScreen, 'buyer'),
    ('Seller', AppRoutes.loginScreen, 'seller'),
    ('Broker', AppRoutes.loginScreen, 'broker'),
    ('Register', AppRoutes.registerScreen, null),
  ]) {
    testWidgets('$label opens $route', (tester) async {
      // A small phone, to catch overflow.
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: LoginRegisterBox(),
            ),
          ),
          getPages: [
            for (final name in [
              AppRoutes.loginScreen,
              AppRoutes.registerScreen,
            ])
              GetPage(name: name, page: () => const SizedBox()),
          ],
        ),
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(Get.currentRoute, route);
      expect(Get.arguments, type);
    });
  }
}
