import 'package:flutter/gestures.dart';

import '../../../../utils/app_imports.dart';
import 'otp_input_screen_controller.dart';
import 'widgets/custom_otp_widget.dart';

class OtpInputScreen extends StatefulWidget {
  const OtpInputScreen({super.key});

  @override
  State<OtpInputScreen> createState() => _OtpInputScreenState();
}

class _OtpInputScreenState extends State<OtpInputScreen> {
  final _con = Get.put(OtpInputScreenController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(30),
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 55),

          // Verification Icon
          Center(
            child: Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mark_email_read_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Heading
          CustomText.kText(
            'Verify Account',
            size: 26,
            weight: FontWeight.w700,
            align: TextAlign.center,
          ),

          const SizedBox(height: 12),

          CustomText.kText(
            'We have sent a 6-digit verification code to',
            size: 14,
            color: Colors.grey.shade600,
            align: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Email / Phone
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: CustomText.kText(
              _con.args.value,
              size: 14,
              weight: FontWeight.w600,
              color: AppColors.primary,
              align: TextAlign.center,
            ),
          ),

          const SizedBox(height: 45),

          // OTP Label
          CustomText.kText(
            'Enter verification code',
            size: 14,
            weight: FontWeight.w600,
            color: const Color(0xFF3F3F3F),
          ),

          const SizedBox(height: 16),
          CustomPinput(
            length: _con.args.length,
            controller: _con.otpController,
            errorText: _con.otpError,
          ),
          const SizedBox(height: 25),

          // Resend OTP
          Center(
            child: Obx(() {
              final canResend = _con.timeLeft.value.inSeconds < 1;

              final duration = _con.timeLeft.value;
              final minutes = duration.inMinutes;
              final seconds = duration.inSeconds % 60;

              return RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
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
                              ..onTap = () => _con.onResentTapped())
                          : null,
                    ),
                  ],
                ),
              );
            }),
          ),

          const SizedBox(height: 45),

          // Verify Button
          // Replace with your existing button and verification method.
          CustomButton(
            text: 'Verify OTP',
            onTap: () {
              if (_con.otpController.text.length < _con.args.length) {
                _con.otpError('Please enter valid 6-digit verification code.');
                return;
              }
              _con.args.onVerify?.call(_con.otpController.text);
            },
          ),

          const SizedBox(height: 25),

          // Security message
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: Colors.grey.shade500,
              ),
              const SizedBox(width: 6),
              Text(
                'Your verification is secure and private',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),

          heightSpace25,
          TextButton(
            onPressed: Get.back,
            child: CustomText.kText(
              'Cancel',
              color: red,
              size: 17,
              weight: FontWeight.w600,
            ),
          ),
          heightSpace40,
        ],
      ),
    );
  }
}
