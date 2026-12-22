import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:bhumi_manthan/views/common_screens/auth_screens/otp_input_screen/widgets/custom_otp_widget.dart';

import 'delete_account_screen_controller.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _con = Get.put(DeleteAccountScreenController());

  static const _deletedItems = [
    'Your profile, name, email and phone number',
    'Your listed properties, projects and events',
    'Saved and favourite properties',
    'Enquiries you have sent or received',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'Delete Account'),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
          children: [
            _warningCard(),
            heightSpace20,
            _con.otpSent.value ? _otpSection() : _sendOtpSection(),
            heightSpace40,
          ],
        ),
      ),
    );
  }

  Widget _warningCard() {
    return AppContainer(
      color: red.withValues(alpha: .06),
      borderColor: red.withValues(alpha: .3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: red.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: red,
                  size: 26,
                ),
              ),
              widthSpace12,
              Expanded(
                child: CustomText.kText(
                  'This action is permanent',
                  size: 18,
                  weight: FontWeight.w700,
                  color: red,
                ),
              ),
            ],
          ),
          heightSpace15,
          CustomText.kText(
            'Deleting your account will permanently remove all your data. '
            'This cannot be undone and you will not be able to recover it '
            'later.',
            size: 14,
            lines: null,
            color: AppColors.secondary,
          ),
          heightSpace15,
          CustomText.kText(
            'What will be deleted:',
            size: 14,
            weight: FontWeight.w600,
          ),
          heightSpace8,
          for (final item in _deletedItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.remove_circle_outline,
                      color: red,
                      size: 16,
                    ),
                  ),
                  widthSpace8,
                  Expanded(
                    child: CustomText.kText(
                      item,
                      size: 13,
                      lines: null,
                      color: AppColors.subtitle,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sendOtpSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomText.kText(
          'To confirm that it is you, we will send a 6-digit verification '
          'code (OTP) to your registered account.',
          size: 14,
          lines: null,
          align: TextAlign.center,
          color: AppColors.subtitle,
        ),
        heightSpace25,
        CustomButton(text: 'Send OTP', color: red, onTap: _con.sendOtp),
        heightSpace10,
        _cancelButton(),
      ],
    );
  }

  Widget _otpSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomText.kText(
          'Enter OTP',
          size: 18,
          weight: FontWeight.w600,
          align: TextAlign.center,
        ),
        heightSpace6,
        CustomText.kText(
          'Enter the 6-digit code sent to your registered account to '
          'permanently delete it.',
          size: 14,
          lines: null,
          align: TextAlign.center,
          color: AppColors.subtitle,
        ),
        heightSpace25,
        CustomPinput(
          length: 6,
          controller: _con.otpController,
          errorText: _con.otpError,
          onChanged: (_) => _con.otpError(''),
        ),
        heightSpace15,
        Center(child: _resendButton()),
        heightSpace20,
        CustomButton(
          text: 'Delete My Account',
          leftIcon: Icons.delete_forever_outlined,
          color: red,
          onTap: _con.deleteNow,
        ),
        heightSpace10,
        _cancelButton(),
      ],
    );
  }

  /// Read inside the screen's Obx, so it updates every second.
  Widget _resendButton() {
    final seconds = _con.secondsLeft.value;
    if (seconds > 0) {
      return CustomText.kText(
        'Resend OTP in 00:${seconds.toString().padLeft(2, '0')}',
        size: 15,
        color: grey,
      );
    }
    return TextButton(
      onPressed: _con.sendOtp,
      child: CustomText.kText(
        'Resend OTP',
        size: 15,
        weight: FontWeight.w600,
        color: AppColors.primary,
      ),
    );
  }

  Widget _cancelButton() {
    return TextButton(
      onPressed: Get.back,
      child: CustomText.kText(
        'Cancel, keep my account',
        size: 15,
        weight: FontWeight.w600,
        color: AppColors.secondary,
      ),
    );
  }
}
