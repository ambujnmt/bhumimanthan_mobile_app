import 'package:flutter/services.dart';

import '../../../../utils/app_imports.dart';
import 'contact_us_controller.dart';

class ContactUs extends StatefulWidget {
  const ContactUs({super.key});

  @override
  State<ContactUs> createState() => _ContactUsState();
}

class _ContactUsState extends State<ContactUs> {
  final _con = Get.put(ContactUsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'Contact Us'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimentions.defaultScreenPadding),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              heightSpace20,
              _form(),
              Obx(() => _officeCard(_con.officeDetails)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondary,
            Color.lerp(AppColors.secondary, white, 0.2)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText.kText(
                      'How can we help you?',
                      size: 22,
                      weight: FontWeight.w700,
                      family: CustomFonts.outfit,
                      color: white,
                    ),
                    const SizedBox(height: 6),
                    CustomText.kText(
                      'Send us a message and our team will get back to you.',
                      size: 13,
                      lines: null,
                      color: white.withValues(alpha: 0.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.support_agent_rounded,
                  size: 34,
                  color: white,
                ),
              ),
            ],
          ),
          Obx(() {
            final phone = _con.officeDetails['phone'];
            final email = _con.officeDetails['email'];
            return AnimatedSize(
              duration: Duration(milliseconds: 250),
              child: phone == null && email == null
                  ? SizedBox(width: Get.width)
                  : Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Row(
                        children: [
                          if (phone != null)
                            Expanded(
                              child: _quickButton(
                                Icons.call_outlined,
                                'Call Us',
                                AppColors.primary,
                                () => makePhoneCall(phone),
                              ),
                            ),
                          if (phone != null && email != null)
                            const SizedBox(width: 12),
                          if (email != null)
                            Expanded(
                              child: _quickButton(
                                Icons.email_outlined,
                                'Email Us',
                                white.withValues(alpha: 0.15),
                                () => _con.sendEmail(email),
                              ),
                            ),
                        ],
                      ),
                    ),
            );
          }),
        ],
      ),
    );
  }

  Widget _quickButton(
    IconData icon,
    String text,
    Color color,
    VoidCallback onTap,
  ) {
    final radius = BorderRadius.circular(AppDimentions.boxRadiusS);
    return Material(
      color: color,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: white),
              const SizedBox(width: 8),
              Flexible(
                child: CustomText.kText(
                  text,
                  size: 14,
                  lines: 1,
                  weight: FontWeight.w600,
                  color: white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form() {
    return AppContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: AppDimentions.boxRadiusXL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Send a Message'),
          heightSpace20,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextfield(
                  isRequired: true,
                  label: 'First Name',
                  hintText: 'First name',
                  inputType: TextInputType.name,
                  capitalization: TextCapitalization.words,
                  maxLines: 1,
                  controller: _con.fnameController,
                  errorText: _con.fnameError,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextfield(
                  label: 'Last Name',
                  hintText: 'Last name',
                  inputType: TextInputType.name,
                  capitalization: TextCapitalization.words,
                  maxLines: 1,
                  controller: _con.lnameController,
                  errorText: _con.lnameError,
                ),
              ),
            ],
          ),
          AppTextfield(
            isRequired: true,
            label: 'Phone',
            hintText: '10-digit phone number',
            inputType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            maxLines: 1,
            controller: _con.phoneController,
            errorText: _con.phoneError,
          ),
          AppTextfield(
            isRequired: true,
            label: 'Email Address',
            hintText: 'you@example.com',
            inputType: TextInputType.emailAddress,
            maxLines: 1,
            controller: _con.emailController,
            errorText: _con.emailError,
          ),
          AppTextfield(
            isRequired: true,
            label: 'Message',
            hintText: 'How can we help you?',
            minLines: 4,
            maxLines: 6,
            inputType: TextInputType.multiline,
            inputAction: TextInputAction.newline,
            capitalization: TextCapitalization.sentences,
            controller: _con.messController,
            errorText: _con.messError,
          ),
          heightSpace4,
          CustomButton(
            text: 'Send Message',
            showLoader: _con.showLoader,
            onTap: _con.onSubmitTapped,
          ),
        ],
      ),
    );
  }

  Widget _officeCard(Map<String, String> details) {
    final rows = [
      for (final (key, label, icon, onTap) in [
        ('phone', 'Phone', Icons.call_outlined, makePhoneCall),
        ('email', 'Email', Icons.email_outlined, _con.sendEmail),
        ('address', 'Address', Icons.location_on_outlined, null),
        ('hours', 'Office Hours', Icons.access_time_rounded, null),
      ])
        if (details[key] case final value?)
          _officeRow(
            icon,
            label,
            value,
            onTap == null ? null : () => onTap(value),
          ),
    ];
    if (rows.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: AppContainer(
        padding: const EdgeInsets.all(16),
        borderRadius: AppDimentions.boxRadiusXL,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_title('Our Office'), const SizedBox(height: 8), ...rows],
        ),
      ),
    );
  }

  Widget _officeRow(
    IconData icon,
    String label,
    String value,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 21, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.kText(label, size: 12, color: AppColors.subtitle),
                  const SizedBox(height: 2),
                  CustomText.kText(
                    value,
                    size: 14,
                    lines: null,
                    weight: FontWeight.w600,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => CustomText.kText(
    text,
    size: 18,
    weight: FontWeight.w700,
    family: CustomFonts.outfit,
  );
}
