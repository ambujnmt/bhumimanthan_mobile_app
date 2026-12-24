import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

import '../../../../../utils/app_imports.dart';
import '../../../../common_screens/auth_screens/otp_input_screen/widgets/custom_otp_widget.dart';
import 'get_organizer_number_screen_controller.dart';
import 'widgets/count_stepper.dart';

class GetOrganizerNumberScreen extends StatefulWidget {
  final String eventId;
  const GetOrganizerNumberScreen({super.key, required this.eventId});

  @override
  State<GetOrganizerNumberScreen> createState() =>
      _GetOrganizerNumberScreenState();
}

class _GetOrganizerNumberScreenState extends State<GetOrganizerNumberScreen> {
  final sc = ScrollController();

  late GetOrganizerNumberScreenController _con;
  @override
  void initState() {
    super.initState();
    _con = Get.put(GetOrganizerNumberScreenController(eventId: widget.eventId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: CustomAppbar(scrollController: sc, title: 'Get Organizer Number'),
      body: Obx(
        () => _con.otp.value == null
            ? ListView(
                controller: sc,
                padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
                children: [
                  Text(
                    'Submit your details.',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Share your details to get oganizer contact details.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Your Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Your details will be shared with the agent or seller.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),

                  AppTextfield(
                    isRequired: true,
                    controller: _con.nameController,
                    capitalization: TextCapitalization.words,
                    inputAction: TextInputAction.next,
                    hintText: 'Enter your full name',
                    label: 'Your Name',
                    errorText: _con.nameError,
                  ),

                  AppTextfield(
                    isRequired: true,
                    hintText: 'Enter email address',
                    controller: _con.emailController,
                    inputType: TextInputType.emailAddress,
                    inputAction: TextInputAction.next,
                    label: 'Email',
                    errorText: _con.emailError,
                  ),

                  AppTextfield(
                    isRequired: true,
                    hintText: '10-digit mobile number',
                    controller: _con.phoneController,
                    inputType: TextInputType.phone,
                    inputAction: TextInputAction.next,
                    label: 'Mobile',
                    errorText: _con.phoneError,
                  ),

                  AppTextfield(
                    isRequired: true,
                    hintText: 'Number of people attending',
                    controller: _con.attendeesController,
                    inputType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    inputAction: TextInputAction.next,
                    label: 'Attendees',
                    errorText: _con.attendeesError,
                    actions: [CountStepper(onStep: _con.changeAttendees)],
                  ),

                  AppTextfield(
                    label: 'Message (Optional)',
                    controller: _con.messageController,
                    inputAction: TextInputAction.next,
                    hintText: 'Type a message',
                    minLines: 3,
                    maxLines: 5,
                  ),

                  heightSpace20,
                  CustomButton(
                    text: 'Submit Details',
                    onTap: () => _con.onSubmit(),
                  ),
                  heightSpace100,
                ],
              )
            : ListView(
                controller: sc,
                padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
                children: [
                  Text(
                    'Verify Your Number',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter verification code to verify you phone number.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  CustomPinput(
                    length: 6,
                    controller: _con.otpController,
                    errorText: _con.otpError,
                    onChanged: (p0) => _con.otpError(''),
                  ),
                  heightSpace15,
                  Center(
                    child: Obx(() {
                      final secondsLeft = _con.secondsLeft.value;
                      final canResend = secondsLeft < 1;

                      final minutes = secondsLeft ~/ 60;
                      final seconds = secondsLeft % 60;

                      return RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                          children: [
                            const TextSpan(text: "Didn't receive the code? "),
                            TextSpan(
                              text: canResend
                                  ? 'Resend OTP'
                                  : 'Resend in ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                color: canResend ? AppColors.primary : grey,
                                fontWeight: FontWeight.w700,
                              ),
                              recognizer: canResend
                                  ? (TapGestureRecognizer()
                                      ..onTap = () => _con.resendOtp())
                                  : null,
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  heightSpace20,
                  Center(
                    child: CustomText.kText('Otp: ${_con.otp.value ?? ''}'),
                  ),
                  heightSpace10,
                  CustomButton(
                    text: 'Verify OTP',
                    onTap: () => _con.verifyOtp(),
                  ),
                  heightSpace100,
                ],
              ),
      ),
    );
  }
}
