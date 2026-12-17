import 'dart:io';

import 'package:bhumi_manthan/shared_prefs/storage/auth_prefs.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

import 'login_screen_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _con = Get.put(LoginScreenController());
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
            'Login to Continue',
            size: 16,
            color: AppColors.subtitle,
          ),
          heightSpace40,
          AppTextfield(
            hintText: 'Email address',
            inputType: TextInputType.emailAddress,
            controller: _con.emailController,
            errorText: _con.emailError,
            maxLines: 1,
          ),
          AppTextfield(
            useObscure: true,
            bottomPad: 0,
            hintText: 'Password',
            controller: _con.passController,
            errorText: _con.passError,
            maxLines: 1,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Get.toNamed(AppRoutes.forgetPasswordScreen),
              child: CustomText.kText('Forgot Password?', color: blue),
            ),
          ),
          heightSpace50,
          CustomButton(text: 'Login', onTap: () => _con.onSubmit()),
          heightSpace30,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText.kText('Don’t have an Account? '),
              InkWell(
                onTap: () => Get.toNamed(AppRoutes.registerScreen),
                child: CustomText.kText(
                  'Sign up',
                  color: AppColors.primary,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),

          heightSpace40,

          TextButton.icon(
            style: ButtonStyle(
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimentions.boxRadiusXS,
                  ),
                ),
              ),

              backgroundColor: WidgetStatePropertyAll(
                blueAccent.withValues(alpha: .08),
              ),
            ),
            iconAlignment: IconAlignment.end,
            onPressed: () async {
              await AuthPrefs.markLoginWithoutLogin();
              Get.offAllNamed(AppRoutes.mainScreen);
            },
            label: CustomText.kText(
              'Countinue without login',
              color: blueAccent,
              weight: FontWeight.bold,
            ),
            icon: Icon(Icons.keyboard_arrow_right, color: blueAccent, size: 24),
          ),
          heightSpace40,
          Row(
            children: [
              Expanded(child: Divider(color: grey[400])),
              widthSpace10,
              CustomText.kText('Or continue with', size: 16, color: grey),
              widthSpace10,
              Expanded(child: Divider(color: grey[400])),
            ],
          ),
          heightSpace20,
          Center(
            child: Platform.isAndroid
                ? GestureDetector(
                    onTap: () => _con.signInWithGoogle(),
                    child: Image.asset(
                      height: 70,
                      width: 70,
                      Images.googleIcon,
                    ),
                  )
                : GestureDetector(
                    onTap: () => AppToast.warning('Coming soon!'),
                    child: Image.asset(height: 70, width: 70, Images.appleIcon),
                  ),
          ),
          heightSpace40,
        ],
      ),
    );
  }
}
