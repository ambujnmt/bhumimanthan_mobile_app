import 'package:flutter/gestures.dart';

import '../../../../../utils/app_imports.dart';
import 'register_screen_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _con = Get.put(RegisterScreenController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
        children: [
          SizedBox(height: Get.mediaQuery.padding.top + 80),
          CustomText.kText(
            'Welcome!',
            size: 30,
            weight: FontWeight.w800,
            family: CustomFonts.outfit,
          ),
          CustomText.kText(
            'Enter your details to Continue',
            size: 16,
            color: AppColors.subtitle,
          ),
          heightSpace30,
          CustomText.kText('Register as', size: 14, weight: FontWeight.w600),
          heightSpace8,
          Obx(
            () => Row(
              children: [
                for (final MapEntry(key: value, value: label)
                    in RegisterScreenController.roles.entries) ...[
                  if (value != RegisterScreenController.roles.keys.first)
                    widthSpace8,
                  Expanded(
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(label, textAlign: TextAlign.center),
                      ),
                      selected: _con.role.value == value,
                      showCheckmark: false,
                      selectedColor: AppColors.primary.withValues(alpha: .12),
                      side: BorderSide(
                        color: _con.role.value == value
                            ? AppColors.primary
                            : grey.shade300,
                      ),
                      labelStyle: TextStyle(
                        color: _con.role.value == value
                            ? AppColors.primary
                            : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => _con.role(value),
                    ),
                  ),
                ],
              ],
            ),
          ),
          heightSpace20,
          AppTextfield(
            maxLines: 1,
            isRequired: true,
            hintText: 'Name',
            inputType: TextInputType.name,
            controller: _con.nameController,
            errorText: _con.nameError,
          ),
          AppTextfield(
            maxLines: 1,
            isRequired: true,
            hintText: 'Email address',
            inputType: TextInputType.emailAddress,
            controller: _con.emailController,
            errorText: _con.emailError,
          ),
          AppTextfield(
            maxLines: 1,
            hintText: 'Mobile Number (Optional)',
            inputType: TextInputType.phone,
            controller: _con.phoneController,
            errorText: _con.phoneError,
          ),
          AppTextfield(
            maxLines: 1,
            isRequired: true,
            useObscure: true,
            hintText: 'Password',
            controller: _con.passController,
            errorText: _con.passError,
          ),
          // AppTextfield(
          //   isRequired: true,
          //   useObscure: true,
          //   bottomPad: 0,
          //   hintText: 'Confirm password',
          //   controller: _con.cPassController,
          //   errorText: _con.cPassError,
          // ),
          heightSpace10,
          Obx(
            () => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  activeColor: AppColors.primary,
                  value: _con.terms.value,
                  onChanged: (value) => _con.terms.toggle(),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                        ),
                        children: [
                          const TextSpan(text: 'I agree to the '),
                          TextSpan(
                            text: 'Terms & Conditions',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () =>
                                  Get.toNamed(AppRoutes.termsAndConditions),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy.',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () =>
                                  Get.toNamed(AppRoutes.privacyPolicy),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          heightSpace15,
          CustomButton(text: 'Sign up', onTap: () => _con.onSubmit()),
          heightSpace30,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText.kText('Already have an Account? '),
              InkWell(
                onTap: Get.back,
                child: CustomText.kText(
                  'Login',
                  color: AppColors.primary,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),

          heightSpace40,
        ],
      ),
    );
  }
}
