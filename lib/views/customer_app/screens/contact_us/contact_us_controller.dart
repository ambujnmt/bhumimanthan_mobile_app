import 'package:url_launcher/url_launcher.dart';

import '../../../../utils/app_imports.dart';
import 'contact_us_success_screen.dart';

class ContactUsController extends GetxController {
  final showLoader = false.obs;

  final fnameController = TextEditingController(),
      lnameController = TextEditingController(),
      phoneController = TextEditingController(),
      emailController = TextEditingController(),
      messController = TextEditingController();

  final fnameError = ''.obs,
      lnameError = ''.obs,
      phoneError = ''.obs,
      emailError = ''.obs,
      messError = ''.obs;

  /// Office phone, email, address and hours, set for the website footer in the
  /// admin panel. Empty until loaded.
  final officeDetails = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _fillUserDetails();
    _loadOfficeDetails();
  }

  void _fillUserDetails() {
    final user = UserController.user.value;
    if (user == null) return;
    final names = user.name.trim().split(RegExp(r'\s+'));
    fnameController.text = names.first;
    lnameController.text = names.skip(1).join(' ');
    emailController.text = user.email;
    // The field takes 10 digits, without +91 or 0 in front.
    final digits = user.phone.replaceAll(RegExp(r'\D'), '');
    phoneController.text = digits.length > 10
        ? digits.substring(digits.length - 10)
        : digits;
  }

  Future<void> _loadOfficeDetails() async {
    final res = await ApiServices().get('/settings/footer', skipLocation: true);
    final data = res.success && res.data is Map ? res.data['data'] : null;
    final footer = data is Map ? data['footer'] : null;
    final contact = footer is Map ? footer['contact'] : null;
    if (isClosed || contact is! Map) return;
    officeDetails.assignAll({
      for (final key in ['phone', 'email', 'address', 'hours'])
        if ('${contact[key] ?? ''}'.trim() case final value
            when value.isNotEmpty)
          key: value,
    });
  }

  Future<void> sendEmail(String email) async {
    try {
      if (await launchUrl(Uri(scheme: 'mailto', path: email))) return;
    } catch (e) {
      debugPrint('Error opening email app: $e');
    }
    AppToast.error('Unable to open the email app.');
  }

  bool _validateForm() {
    final phone = phoneController.text.trim();
    fnameError(fnameController.text.trim().isEmpty ? 'Required.' : '');
    phoneError(
      RegExp(r'^[6-9]\d{9}$').hasMatch(phone)
          ? ''
          : 'Please enter a valid 10-digit phone number.',
    );
    emailError(
      GetUtils.isEmail(emailController.text.trim())
          ? ''
          : 'Please enter a valid email address.',
    );
    messError(
      messController.text.trim().isEmpty ? 'Please enter your message.' : '',
    );
    return [
      fnameError,
      phoneError,
      emailError,
      messError,
    ].every((error) => error.value.isEmpty);
  }

  /// Shows the errors of a 422 response below their fields.
  void _showServerErrors(dynamic data) {
    final errors = data is Map ? data['errors'] : null;
    if (errors is! Map) return;
    final fields = {
      'fname': fnameError,
      'lname': lnameError,
      'phone': phoneError,
      'email': emailError,
      'message': messError,
    };
    for (final MapEntry(:key, value: error) in fields.entries) {
      final messages = errors[key];
      if (messages is List && messages.isNotEmpty) error('${messages.first}');
    }
  }

  Future<void> onSubmitTapped() async {
    if (showLoader.value || !_validateForm()) return;
    closeKeyboard();
    showLoader(true);
    final email = emailController.text.trim();
    final res = await ApiServices().post(
      '/contact',
      payload: {
        'fname': fnameController.text.trim(),
        'lname': lnameController.text.trim(),
        'phone': phoneController.text.trim(),
        'email': email,
        'message': messController.text.trim(),
      },
      showErrorToast: true,
      skipLocation: true,
    );
    if (isClosed) return;
    showLoader(false);
    if (!res.success) {
      _showServerErrors(res.data);
      return;
    }
    Get.off(() => ContactUsSuccessScreen(email: email));
  }
}
