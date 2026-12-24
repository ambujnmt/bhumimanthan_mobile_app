import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/get_organizer_number_screen/get_organizer_number_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/get_organizer_number_screen/get_organizer_number_screen_controller.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/get_organizer_number_screen/widgets/count_stepper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Otherwise the next test gets the controller of the previous one.
  tearDown(Get.reset);

  testWidgets('attendees is 1 by default, at least 1, and sent as an int', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await SharedPrefs.init();
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/events/register')) {
        return http.Response('{"message":"stop here"}', 400);
      }
      return http.Response(
        '{"data":{"debug_otp":"111111","verification_token":"token"}}',
        200,
      );
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        const GetMaterialApp(home: GetOrganizerNumberScreen(eventId: '1')),
      );
      final con = Get.find<GetOrganizerNumberScreenController>();
      con.nameController.text = 'Test User';
      con.emailController.text = 'user@example.com';
      con.phoneController.text = '9876543210';
      expect(con.attendeesController.text, '1');

      for (final value in ['', '0']) {
        con.attendeesController.text = value;
        await con.onSubmit();
        await tester.pump();
        expect(find.text('Attendees must be at least 1'), findsOneWidget);
      }
      expect(requests, isEmpty);

      Future<void> settle() async {
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      final field = find.byWidgetPredicate(
        (w) => w is EditableText && w.controller == con.attendeesController,
      );
      await tester.enterText(field, 'a3.');
      expect(con.attendeesController.text, '3');

      con.onSubmit();
      await settle();
      expect(con.attendeesError.value, '');
      con.otpController.text = '111111';
      con.verifyOtp();
      await settle();
      expect(requests.last.url.path, endsWith('/events/register'));
      expect(jsonDecode(requests.last.body)['attendees'], 3);

      // Let the toast and the timer end.
      await tester.pump(const Duration(seconds: 46));
      await tester.pumpAndSettle();
    }, () => client);
  });

  testWidgets('arrows and swipe change the attendees, not the scroll', (
    tester,
  ) async {
    // Small, so that the form itself can scroll.
    tester.view.physicalSize = const Size(720, 1200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await SharedPrefs.init();
    await tester.pumpWidget(
      const GetMaterialApp(home: GetOrganizerNumberScreen(eventId: '1')),
    );
    final con = Get.find<GetOrganizerNumberScreenController>();
    String count() => con.attendeesController.text;
    final stepper = find.byType(CountStepper);
    final sc = tester.widget<ListView>(find.byType(ListView)).controller!;
    sc.jumpTo(300);
    await tester.pumpAndSettle();
    expect(sc.offset, 300);
    await tester.ensureVisible(stepper);
    await tester.pumpAndSettle();

    final up = find.byIcon(Icons.keyboard_arrow_up_rounded);
    final down = find.byIcon(Icons.keyboard_arrow_down_rounded);
    await tester.tap(up);
    await tester.tap(up);
    expect(count(), '3');
    await tester.tap(down);
    expect(count(), '2');

    final position = tester.getTopLeft(stepper);
    await tester.drag(stepper, const Offset(0, -100));
    await tester.pumpAndSettle();
    final swipedUp = int.parse(count());
    expect(swipedUp, greaterThan(4));
    await tester.drag(stepper, const Offset(0, 50));
    await tester.pumpAndSettle();
    expect(int.parse(count()), lessThan(swipedUp));
    await tester.drag(stepper, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(count(), '1');
    expect(tester.getTopLeft(stepper), position);

    con.attendeesController.clear();
    await tester.tap(up);
    expect(count(), '1');
  });
}
