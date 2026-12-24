import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/get_organizer_number_screen/get_organizer_number_screen.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/get_organizer_number_screen/get_organizer_number_screen_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('OTP can be resent only after the timer ends', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await SharedPrefs.init();
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('{"data":{"debug_otp":"11111$calls"}}', 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        const GetMaterialApp(home: GetOrganizerNumberScreen(eventId: '1')),
      );
      final con = Get.find<GetOrganizerNumberScreenController>();
      con.nameController.text = 'Test User';
      con.emailController.text = 'user@example.com';
      con.phoneController.text = '9876543210';

      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      final waiting = find.textContaining('Resend in 00:', findRichText: true);
      final resend = find.textContaining('Resend OTP', findRichText: true);

      con.onSubmit();
      await settle();
      expect(calls, 1);
      expect(waiting, findsOneWidget);
      expect(resend, findsNothing);

      con.resendOtp();
      await settle();
      expect(calls, 1);

      await tester.pump(const Duration(seconds: 45));
      expect(con.secondsLeft.value, 0);
      expect(resend, findsOneWidget);

      con.otpController.text = '123';
      await tester.tapOnText(find.textRange.ofSubstring('Resend OTP'));
      await settle();
      expect(calls, 2);
      expect(con.otp.value, '111112');
      expect(con.otpController.text, isEmpty);
      expect(waiting, findsOneWidget);

      // Let the toast and the timer end.
      await tester.pump(const Duration(seconds: 46));
      await tester.pumpAndSettle();
    }, () => client);
  });
}
