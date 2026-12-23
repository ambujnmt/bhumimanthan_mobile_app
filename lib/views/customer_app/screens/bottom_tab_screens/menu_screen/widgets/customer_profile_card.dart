import '../../../../../../utils/app_imports.dart';

class CustomerProfileCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onEdit;

  const CustomerProfileCard({
    super.key,
    required this.user,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondary,
            Color.lerp(AppColors.secondary, Colors.white, 0.2)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _avatar(),
              const SizedBox(width: 14),
              Expanded(
                child: CustomText.kText(
                  user.name.isEmpty ? 'Welcome!' : user.name,
                  size: 18,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              _editButton(),
            ],
          ),
          if (user.email.isNotEmpty || user.phone.isNotEmpty) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.2)),
            const SizedBox(height: 14),
          ],
          if (user.email.isNotEmpty) _infoRow(Icons.email_outlined, user.email),
          if (user.email.isNotEmpty && user.phone.isNotEmpty)
            const SizedBox(height: 8),
          if (user.phone.isNotEmpty) _infoRow(Icons.phone_outlined, user.phone),
        ],
      ),
    );
  }

  Widget _avatar() {
    final image = user.profileImage;
    return Container(
      height: 62,
      width: 62,
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: image == null || image.isEmpty
            ? Icon(Icons.person_rounded, size: 36, color: AppColors.secondary)
            : AppNetworkImage(imgUrl: image, fit: BoxFit.cover),
      ),
    );
  }

  Widget _editButton() {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.edit_outlined, size: 15, color: Colors.white),
              const SizedBox(width: 5),
              CustomText.kText(
                'Edit',
                size: 12,
                weight: FontWeight.w600,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white70),
        const SizedBox(width: 8),
        Expanded(
          child: CustomText.kText(
            value,
            size: 12,
            lines: 1,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
