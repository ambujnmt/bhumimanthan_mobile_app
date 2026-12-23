import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/otp_input_screen/widgets/custom_otp_widget.dart';
import 'package:bhumi_manthan/views/customer_app/screens/enquiry_screen/enquiry_screen_controller.dart';
import 'package:flutter/gestures.dart';

import 'widgets/pes_checkboz.dart';

class PropertyEnquiryScreen extends StatefulWidget {
  const PropertyEnquiryScreen({super.key});

  @override
  State<PropertyEnquiryScreen> createState() => _PropertyEnquiryScreenState();
}

class _PropertyEnquiryScreenState extends State<PropertyEnquiryScreen> {
  final _con = Get.put(PropertyEnquiryScreenController());

  final sc = ScrollController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppbar(scrollController: sc, title: 'Enquiry'),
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
                          'Send your enquiry.',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Share your details and our team can help you with '
                          'pricing, availability and more.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 22),

                        Text(
                          'Your Details',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Your details will be used to respond to your property enquiry.',
                          textAlign: TextAlign.center,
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
                          label: 'Name',
                          errorText: _con.nameError,
                          maxLines: 1,
                          actions: [
                            ListenableBuilder(
                              listenable: _con.nameController,
                              builder: (context, child) =>
                                  _con.nameController.text.isEmpty
                                  ? SizedBox.shrink()
                                  : InkWell(
                                      onTap: () => _con.nameController.clear(),
                                      child: Icon(Icons.close),
                                    ),
                            ),
                          ],
                        ),
                        AppTextfield(
                          isRequired: true,
                          hintText: 'you@example.com',
                          controller: _con.emailController,
                          inputType: TextInputType.emailAddress,
                          inputAction: TextInputAction.next,
                          label: 'Email',
                          errorText: _con.emailError,
                          maxLines: 1,
                          actions: [
                            ListenableBuilder(
                              listenable: _con.emailController,
                              builder: (context, child) =>
                                  _con.emailController.text.isEmpty
                                  ? SizedBox.shrink()
                                  : InkWell(
                                      onTap: () => _con.emailController.clear(),
                                      child: Icon(Icons.close),
                                    ),
                            ),
                          ],
                        ),
                        AppTextfield(
                          isRequired: true,
                          hintText: '10-digit mobile number',
                          controller: _con.phoneController,
                          inputType: TextInputType.phone,
                          inputAction: TextInputAction.next,
                          label: 'Mobile',
                          errorText: _con.phoneError,
                          maxLines: 1,
                          actions: [
                            ListenableBuilder(
                              listenable: _con.phoneController,
                              builder: (context, child) =>
                                  _con.phoneController.text.isEmpty
                                  ? SizedBox.shrink()
                                  : InkWell(
                                      onTap: () => _con.phoneController.clear(),
                                      child: Icon(Icons.close),
                                    ),
                            ),
                          ],
                        ),

                        Obx(
                          () => CommunicationConsent(
                            value: _con.consent.value,
                            onChanged: (value) => _con.consent(value),
                          ),
                        ),
                        heightSpace20,
                        CustomButton(
                          text: 'Send Enquiry',
                          onTap: () => _con.onSendOtp(),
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
                          'Phone Verification',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Please enter verification code sent on your phone number.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 22),

                        const SizedBox(height: 16),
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
                            'OTP: ${_con.otp.value ?? 'otp'}',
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

  // Widget _buildPropertyCard(ThemeData theme) {
  //   return AppContainer(
  //     child: Row(
  //       children: [
  //         ClipRRect(
  //           borderRadius: BorderRadius.circular(12),
  //           child: SizedBox(
  //             width: 100,
  //             height: 100,
  //             child: AppNetworkImage(
  //               imgUrl: _con.property.mainImage,
  //               fit: BoxFit.cover,
  //             ),
  //           ),
  //         ),
  //         const SizedBox(width: 14),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 _con.property.title,
  //                 maxLines: 2,
  //                 overflow: TextOverflow.ellipsis,
  //                 style: theme.textTheme.titleMedium?.copyWith(
  //                   fontWeight: FontWeight.w800,
  //                 ),
  //               ),
  //               const SizedBox(height: 7),
  //               Row(
  //                 children: [
  //                   Icon(
  //                     Icons.location_on_outlined,
  //                     size: 16,
  //                     color: theme.colorScheme.onSurfaceVariant,
  //                   ),
  //                   const SizedBox(width: 4),
  //                   Expanded(
  //                     child: Text(
  //                       _con.property.location,
  //                       maxLines: 2,
  //                       overflow: TextOverflow.ellipsis,
  //                       style: theme.textTheme.bodySmall,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               const SizedBox(height: 7),
  //               Text(
  //                 formatShortPrice(_con.property.price),
  //                 style: theme.textTheme.titleSmall?.copyWith(
  //                   color: theme.colorScheme.primary,
  //                   fontWeight: FontWeight.w800,
  //                 ),
  //               ),
  //               const SizedBox(height: 5),
  //               Text(
  //                 _con.property.propertyType,
  //                 style: theme.textTheme.bodySmall?.copyWith(
  //                   color: theme.colorScheme.onSurfaceVariant,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
