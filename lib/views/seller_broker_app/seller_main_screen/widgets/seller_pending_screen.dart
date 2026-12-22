import '../../../../utils/app_imports.dart';

/// Shown to a seller or broker until the admin assigns them a role, like the
/// website does.
class SellerPendingScreen extends StatelessWidget {
  final UserModel user;

  const SellerPendingScreen({super.key, required this.user});

  static const _title = Color(0xff001737);
  static const _text = Color(0xff62748E);
  static const _warning = Color(0xff9a4a10);

  String get _roleLabel => user.role.isEmpty ? 'User' : firstCap(user.role);

  Future<void> _checkAgain() async {
    AppLoader.show();
    final isLoaded = await UserController.getUser();
    await AppLoader.close();
    if (!isLoaded) {
      AppToast.error('Unable to check. Please try again.');
    } else if (UserController.user.value?.hasDashboardAccess != true) {
      AppToast.show('Role is not assigned yet.');
    }
    // When it is assigned, the main screen opens the dashboard by itself.
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    return Scaffold(
      backgroundColor: const Color(0xfff4f5fa),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppDimentions.defaultScreenPadding,
            Get.mediaQuery.padding.top + 16,
            AppDimentions.defaultScreenPadding,
            24,
          ),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(height: 6, color: primary),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: .1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shield_outlined,
                          size: 34,
                          color: primary,
                        ),
                      ),
                      heightSpace20,
                      CustomText.kText(
                        '${_roleLabel.toUpperCase()} ACCOUNT',
                        size: 12,
                        weight: FontWeight.w600,
                        color: _text,
                      ),
                      heightSpace6,
                      CustomText.kText(
                        'Hello ${user.name.isEmpty ? _roleLabel : user.name}, '
                        'your dashboard is not active yet',
                        size: 21,
                        lines: 4,
                        weight: FontWeight.w700,
                        color: _title,
                        align: TextAlign.center,
                      ),
                      if (user.memberId?.isNotEmpty == true) ...[
                        heightSpace12,
                        _memberId(primary),
                      ],
                      heightSpace12,
                      CustomText.kText(
                        'Your dashboard will be available once the admin '
                        'assigns a role to your account. The menus and '
                        'features you get depend on the role and permissions '
                        'given by the admin.',
                        size: 14,
                        lines: 10,
                        color: _text,
                        align: TextAlign.center,
                      ),
                      heightSpace20,
                      _waitingNote(primary),
                      heightSpace24,
                      CustomButton(
                        text: 'Check Again',
                        leftIcon: Icons.refresh_rounded,
                        onTap: _checkAgain,
                      ),
                      heightSpace10,
                      CustomButton(
                        text: 'Logout',
                        leftIcon: Icons.logout_rounded,
                        color: red.shade50,
                        textColor: red.shade600,
                        border: Border.all(color: red.shade100),
                        onTap: UserController.logoutWithConfirm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _memberId(Color primary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: primary.withValues(alpha: .3)),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$_roleLabel ID: ',
              style: const TextStyle(color: _text, fontWeight: FontWeight.w500),
            ),
            TextSpan(
              text: user.memberId,
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w700,
                letterSpacing: .5,
              ),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _waitingNote(Color primary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primary.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, size: 18, color: _warning),
          widthSpace10,
          Expanded(
            child: CustomText.kText(
              'Waiting for admin to assign a role. Tap "Check Again" after '
              'it is assigned.',
              size: 13,
              lines: 4,
              weight: FontWeight.w500,
              color: _warning,
            ),
          ),
        ],
      ),
    );
  }
}
