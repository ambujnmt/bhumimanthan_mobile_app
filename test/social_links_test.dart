import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/widgets/social_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('links are loaded once, and again only after a failure', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefs.init();
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return calls == 1
          ? http.Response('{}', 500)
          : http.Response(
              '{"data":{"footer":{"social":{"facebook":"facebook.com/x"}}}}',
              200,
            );
    });

    await http.runWithClient(() async {
      final sc = ScrollController();
      await tester.pumpWidget(
        GetMaterialApp(
          home: ListView(
            controller: sc,
            children: const [SocialLinks(), SizedBox(height: 5000)],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('FOLLOW US'), findsNothing);

      for (var i = 0; i < 3; i++) {
        sc.jumpTo(3000);
        await tester.pumpAndSettle();
        expect(find.byType(SocialLinks), findsNothing);
        sc.jumpTo(0);
        await tester.pumpAndSettle();
        expect(find.text('FOLLOW US'), findsOneWidget);
        expect(calls, 2);
      }
    }, () => client);
  });
}
