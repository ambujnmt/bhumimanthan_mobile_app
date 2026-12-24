import 'dart:async';

import 'package:bhumi_manthan/controllers/auth_controller.dart';
import 'package:bhumi_manthan/views/customer_app/models/organizer_contact_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/event_details_screen_controller.dart';

import 'organizer_contact_screen.dart';

class GetOrganizerNumberScreenController extends GetxController {
  static const resendWait = 45;

  final String eventId;
  GetOrganizerNumberScreenController({required this.eventId});

  final user = UserController.user.value;

  final _api = ApiServices();

  final otp = Rxn<String>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final attendeesController = TextEditingController(text: '1');
  final messageController = TextEditingController();

  final otpController = TextEditingController();

  final nameError = ''.obs;
  final emailError = ''.obs;
  final phoneError = ''.obs;
  final attendeesError = ''.obs;
  final otpError = ''.obs;

  /// Seconds left before the OTP can be sent again.
  final secondsLeft = 0.obs;
  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    if (isClosed) return;
    secondsLeft(resendWait);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsLeft.value <= 1) timer.cancel();
      secondsLeft.value--;
    });
  }

  /// Adds [change] to the attendees count, which never goes below 1.
  void changeAttendees(int change) {
    final count = int.tryParse(attendeesController.text.trim()) ?? 0;
    final newCount = count + change;
    attendeesController.text = '${newCount < 1 ? 1 : newCount}';
    attendeesError('');
  }

  Future<void> onSubmit() async {
    if (!_validateForm()) return;
    closeKeyboard();
    AppLoader.show();
    otp.value = await AuthController.sendPhoneOtp(phoneController.text);
    AppLoader.close();
    if (otp.value != null) _startTimer();
  }

  Future<void> resendOtp() async {
    if (secondsLeft.value > 0) return;
    closeKeyboard();
    AppLoader.show();
    final newOtp = await AuthController.sendPhoneOtp(phoneController.text);
    await AppLoader.close();
    // Keep the OTP section open if resending fails.
    if (newOtp == null) return;
    otp.value = newOtp;
    otpController.clear();
    otpError('');
    _startTimer();
    AppToast.success('OTP resent successfully.');
  }

  Future<void> verifyOtp() async {
    if (otpController.text.isEmpty) {
      otpError('Please enter valid otp');
      return;
    }
    closeKeyboard();
    AppLoader.show();
    final otpToken = await AuthController.verifyPhoneOtp(
      phoneController.text,
      otpController.text,
    );
    await AppLoader.close();
    if (otpToken == null) return;
    _getOrganizerNumber(otpToken);
  }

  Future<void> _getOrganizerNumber(String otpToken) async {
    AppLoader.show();
    final res = await _api.post(
      '/events/register',
      payload: {
        "event": eventId,
        "name": nameController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "phone_verification_token": otpToken,
        "attendees": int.parse(attendeesController.text.trim()),
        "message": messageController.text,
      },
      showErrorToast: true,
      skipLocation: true,
    );
    await AppLoader.close();
    if (!res.success) return;

    final data = JsonParser.tryParse(
      res.data['data'],
      (json) => EventOrganizerModel.fromJson(json),
    );

    if (data == null) {
      AppToast.error('Something went wrong, Please try again.');
      return;
    }

    findController<EventDetailsScreenController>()?.eventOrganizer.value = data;

    Get.off(() => OrganizerContactScreen(data: data));
  }

  bool _validateForm() {
    bool isValid = true;

    // Name
    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Please enter your name';
      isValid = false;
    } else if (nameController.text.trim().length < 3) {
      nameError.value = 'Name must be at least 3 characters';
      isValid = false;
    } else {
      nameError.value = '';
    }

    // Email (Optional)
    final email = emailController.text.trim();

    if (!GetUtils.isEmail(email)) {
      emailError.value = 'Please enter a valid email address';
      isValid = false;
    } else {
      emailError.value = '';
    }

    // Phone
    final phone = phoneController.text.trim();

    if (!GetUtils.isPhoneNumber(phone)) {
      phoneError.value = 'Please enter valid 10-digit phone number';
      isValid = false;
    } else {
      phoneError.value = '';
    }

    // Attendees
    final attendees = int.tryParse(attendeesController.text.trim());

    if (attendees == null || attendees < 1) {
      attendeesError.value = 'Attendees must be at least 1';
      isValid = false;
    } else {
      attendeesError.value = '';
    }

    return isValid;
  }

  @override
  void onInit() {
    super.onInit();
    nameController.text = user?.name ?? '';
    emailController.text = user?.email ?? '';
    phoneController.text = user?.phone ?? '';
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
