import 'package:bhumi_manthan/views/customer_app/screens/agent_contact_screens/submit_user_details/submit_user_details_controller.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/otp_input_screen/widgets/custom_otp_widget.dart';
import 'package:flutter/gestures.dart';

import '../../../../../utils/app_imports.dart';

class SubmitUserDetails extends StatefulWidget {
  const SubmitUserDetails({super.key});

  @override
  State<SubmitUserDetails> createState() => _SubmitUserDetailsState();
}

class _SubmitUserDetailsState extends State<SubmitUserDetails> {
  final _con = Get.put(SubmitUserDetailsController());

  final sc = ScrollController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: CustomAppbar(scrollController: sc, title: 'Get Number'),
      body: _con.payload == null
          ? ApiErrorWidget()
          : Obx(
              () => _con.otp.value == null
                  ? ListView(
                      controller: sc,
                      padding: EdgeInsets.all(
                        AppDimentions.defaultScreenPadding,
                      ),
                      children: [
                        Text(
                          'Submit your details.',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Share your details to get agent/seller contact details.',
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
                      padding: EdgeInsets.all(
                        AppDimentions.defaultScreenPadding,
                      ),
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
                        const SizedBox(height: 25),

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
                                  const TextSpan(
                                    text: "Didn't receive the code? ",
                                  ),
                                  TextSpan(
                                    text: canResend
                                        ? 'Resend OTP'
                                        : 'Resend in ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                                    style: TextStyle(
                                      color: canResend
                                          ? AppColors.primary
                                          : grey,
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
                          child: CustomText.kText(
                            'Otp: ${_con.otp.value ?? ''}',
                          ),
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
