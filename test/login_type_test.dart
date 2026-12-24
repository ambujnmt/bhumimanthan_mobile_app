import 'package:bhumi_manthan/controllers/auth_controller.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/login_screen/login_screen.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/login_screen/login_screen_controller.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/register_screen/register_screen.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/register_screen/register_screen_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _openLogin(WidgetTester tester, {String? type}) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  await SharedPrefs.init();
  await tester.pumpWidget(
    GetMaterialApp(
      home: const Text('menu'),
      getPages: [
        GetPage(name: AppRoutes.loginScreen, page: () => const LoginScreen()),
        GetPage(
          name: AppRoutes.registerScreen,
          page: () => const RegisterScreen(),
        ),
      ],
    ),
  );
  Get.toNamed(AppRoutes.loginScreen, arguments: type);
  await tester.pumpAndSettle();
}

const _withoutLogin = 'Countinue without login';

void main() {
  test('register role becomes the login type', () {
    expect(AuthController.loginType('customer'), 'buyer');
    expect(AuthController.loginType('seller'), 'seller');
    expect(AuthController.loginType('broker'), 'broker');
  });

  testWidgets('buyer login from the menu hides only the without login option', (
    tester,
  ) async {
    await _openLogin(tester, type: 'buyer');
    expect(find.text('Login as'), findsNothing);
    expect(find.text(_withoutLogin), findsNothing);
    expect(find.text('Or continue with'), findsOneWidget);
  });

  testWidgets('login is for a buyer by default, with social login', (
    tester,
  ) async {
    await _openLogin(tester);
    expect(Get.find<LoginScreenController>().type.value, 'buyer');
    expect(find.text('Or continue with'), findsOneWidget);
    expect(find.text('Buyer Login'), findsOneWidget);
    expect(find.text(_withoutLogin), findsOneWidget);

    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(Get.find<RegisterScreenController>().role.value, 'customer');
  });

  testWidgets('login accepts an email or a phone number', (tester) async {
    await _openLogin(tester);
    expect(
      find.textContaining('Enter your email or phone number'),
      findsOneWidget,
    );
    final con = Get.find<LoginScreenController>();
    // The password stays empty, so nothing is sent.
    for (final (value, error) in [
      ('', 'Please enter your email or phone number'),
      ('abc', 'Please enter a valid email or phone number'),
      ('12345', 'Please enter a valid email or phone number'),
      ('user@example.com', ''),
      ('9876543210', ''),
      ('+919876543210', ''),
    ]) {
      con.loginController.text = value;
      await con.onSubmit();
      expect(con.loginError.value, error, reason: value);
    }
  });

  testWidgets('account type can be picked on the default login', (
    tester,
  ) async {
    await _openLogin(tester);
    expect(find.text('Login as'), findsOneWidget);

    await tester.tap(find.text('Seller'));
    await tester.pumpAndSettle();
    expect(Get.find<LoginScreenController>().type.value, 'seller');
    expect(find.text('Seller Login'), findsOneWidget);
    expect(find.text('Or continue with'), findsNothing);
    expect(find.text(_withoutLogin), findsOneWidget);

    await tester.tap(find.text('Buyer'));
    await tester.pumpAndSettle();
    expect(find.text('Or continue with'), findsOneWidget);
  });

  testWidgets('register shows Buyer but sends customer', (tester) async {
    await _openLogin(tester);
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Customer'), findsNothing);
    final con = Get.find<RegisterScreenController>();
    await tester.tap(find.text('Broker'));
    expect(con.role.value, 'broker');
    await tester.tap(find.text('Buyer'));
    expect(con.role.value, 'customer');
  });

  testWidgets('register from login can go back to login', (tester) async {
    await _openLogin(tester);
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Already have an Account? '), findsOneWidget);
    expect(find.byType(CustomAppbar), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('register from the menu has an app bar, not login', (
    tester,
  ) async {
    await _openLogin(tester);
    Get.back();
    await tester.pumpAndSettle();
    Get.toNamed(AppRoutes.registerScreen);
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Already have an Account? '), findsNothing);
    expect(find.text('Login'), findsNothing);

    expect(find.byType(CustomAppbar), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsOneWidget);
  });

  testWidgets('login has an app bar only if it can go back', (tester) async {
    await _openLogin(tester);
    expect(find.byType(CustomAppbar), findsOneWidget);

    Get.offAllNamed(AppRoutes.loginScreen);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(CustomAppbar), findsNothing);
  });

  for (final (type, label) in [('seller', 'Seller'), ('broker', 'Broker')]) {
    testWidgets('$type login has no social login', (tester) async {
      await _openLogin(tester, type: type);
      expect(Get.find<LoginScreenController>().type.value, type);
      expect(find.text('$label Login'), findsOneWidget);
      expect(find.text('Login as'), findsNothing);
      expect(find.text('Or continue with'), findsNothing);
      expect(find.text(_withoutLogin), findsNothing);

      await tester.tap(find.text('Sign up'));
      await tester.pumpAndSettle();
      expect(Get.find<RegisterScreenController>().role.value, type);
    });
  }
}
