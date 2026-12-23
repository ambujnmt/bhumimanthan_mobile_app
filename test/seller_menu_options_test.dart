import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/menu_screen/widgets/seller_menu_options.dart';
import 'package:bhumi_manthan/views/customer_app/screens/bottom_tab_screens/menu_screen/widgets/seller_tab_page.dart';
import 'package:flutter_test/flutter_test.dart';

UserModel _seller({dynamic adminRoleId}) => UserModel.fromJson({
  'id': 1,
  'role': 'seller',
  'admin_role_id': adminRoleId,
});

Widget _menu(UserModel user) => GetMaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(child: SellerMenuOptions(user: user)),
  ),
);

void main() {
  testWidgets('seller with a role gets all the options', (tester) async {
    await tester.pumpWidget(_menu(_seller(adminRoleId: 3)));
    for (final title in [
      'Dashboard',
      'My Properties',
      'My Projects',
      'My Events',
      'Plans',
      'Property Enquiries',
      'Project Enquiries',
      'Event Enquiries',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('seller without a role gets only the waiting option', (
    tester,
  ) async {
    await tester.pumpWidget(_menu(_seller()));
    expect(find.text('Dashboard not active yet'), findsOneWidget);
    expect(find.text('My Properties'), findsNothing);
    expect(find.text('Plans'), findsNothing);
  });

  const tab = Scaffold(
    appBar: CustomAppbar(title: 'Properties', showLeading: false),
  );

  testWidgets('seller tab has no back button in the seller app', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: tab));
    expect(find.text('Properties'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('seller tab opened from the menu goes back', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Text('menu'),
        getPages: [
          GetPage(
            name: '/tab',
            page: () => const SellerTabPage(child: tab),
          ),
        ],
      ),
    );
    Get.toNamed('/tab');
    await tester.pumpAndSettle();
    expect(find.text('Properties'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsOneWidget);
    expect(find.text('Properties'), findsNothing);
  });
}
