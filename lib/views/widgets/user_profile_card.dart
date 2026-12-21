import '../../utils/app_imports.dart';

class UserProfileCard extends StatelessWidget {
  UserProfileCard({super.key});

  final user = UserController.user;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => user.value == null
          ? SizedBox.shrink()
          : UserController.isSeller()
          ? SellerProfileCard(user: user.value!)
          : AppContainer(
              child: Row(
                children: [
                  AppContainer(
                    height: 55,
                    width: 55,
                    clip: Clip.hardEdge,
                    padding: EdgeInsets.zero,
                    shape: BoxShape.circle,
                    child: user.value?.profileImage == null
                        ? Icon(
                            Icons.person_rounded,
                            size: 34,
                            color: AppColors.secondary,
                          )
                        : AppNetworkImage(
                            imgUrl: user.value?.profileImage,
                            fit: BoxFit.cover,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText.kText(
                          user.value?.name ?? 'Welcome!',
                          size: 18,
                          weight: FontWeight.w700,
                        ),
                        const SizedBox(height: 5),
                        CustomText.kText(
                          user.value?.email ?? 'Login to access your account',
                          size: 12,
                          color: Colors.grey.shade600,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class SellerProfileCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onTap;

  const SellerProfileCard({super.key, required this.user, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            backgroundImage:
                user.profileImage != null && user.profileImage!.isNotEmpty
                ? NetworkImage(user.profileImage!)
                : null,
            child: user.profileImage == null || user.profileImage!.isEmpty
                ? Icon(Icons.person, size: 30, color: AppColors.primary)
                : null,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _statusBadge(user.status, _statusColor(user.status)),
                  ],
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      user.role.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (user.isVerified)
                      const Icon(Icons.verified, size: 15, color: Colors.blue),
                    if (user.isVerified) const SizedBox(width: 3),
                    if (user.isVerified)
                      const Text(
                        'Verified',
                        style: TextStyle(fontSize: 11, color: Colors.blue),
                      ),
                  ],
                ),

                const SizedBox(height: 10),

                _infoRow(Icons.email_outlined, user.email),
                const SizedBox(height: 5),
                _infoRow(Icons.phone_outlined, user.phone),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.grey),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            value.isEmpty ? 'Not available' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.orange;
      case 'blocked':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
