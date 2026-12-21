import '../../../utils/app_imports.dart';

/// Card of the seller's property and project lists.
class SellerListingCard extends StatelessWidget {
  final String? image;
  final String badge;
  final String title;
  final String location;
  final String details;
  final String price;
  final IconData footerIcon;
  final String footer;
  final String approvalStatus;
  final String? note;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SellerListingCard({
    super.key,
    required this.image,
    required this.badge,
    required this.title,
    required this.location,
    this.details = '',
    required this.price,
    required this.footerIcon,
    required this.footer,
    required this.approvalStatus,
    this.note,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isApproved = approvalStatus == 'approved';
    final statusColor = isApproved ? green : grey;

    return InkWell(
      onTap: onTap,
      child: AppContainer(
        padding: EdgeInsets.all(AppDimentions.screenPaddingXS),
        clip: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _image(),
                widthSpace10,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomText.kText(
                              title,
                              weight: FontWeight.bold,
                            ),
                          ),
                          _menu(),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: grey,
                          ),
                          widthSpace4,
                          Expanded(child: _smallText(location)),
                        ],
                      ),
                      if (details.isNotEmpty) _smallText(details),
                      CustomText.kText(
                        price,
                        size: 16,
                        lines: 1,
                        weight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 24, color: grey.shade200),
            Row(
              children: [
                Icon(footerIcon, size: 17, color: grey),
                widthSpace5,
                Expanded(child: _smallText(footer)),
                widthSpace5,
                Icon(
                  isApproved ? Icons.check_circle : Icons.info_outline,
                  size: 15,
                  color: statusColor,
                ),
                widthSpace4,
                CustomText.kText(
                  approvalStatus.replaceAll('_', ' ').toUpperCase(),
                  size: 11,
                  color: statusColor,
                ),
              ],
            ),
            if (!isApproved && (note ?? '').isNotEmpty) ...[
              heightSpace10,
              AppContainer(
                padding: EdgeInsets.all(AppDimentions.screenPaddingXS),
                borderRadius: AppDimentions.boxRadiusXXS,
                color: orange.withValues(alpha: .08),
                child: CustomText.kText(
                  'Admin note: $note',
                  size: 12,
                  lines: 3,
                  color: deepOrange,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _image() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXXS),
          child: AppNetworkImage(
            imgUrl: image,
            height: 100,
            width: 100,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 6,
          left: 6,
          right: 6,
          // Long badges like "Under Construction" shrink to the image width.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AppContainer(
              borderRadius: AppDimentions.boxRadiusXXS,
              color: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: CustomText.kText(
                badge,
                size: 11,
                color: white,
                weight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _smallText(String text) =>
      CustomText.kText(text, size: 12, lines: 1, color: grey);

  /// Three dots with the edit and delete options.
  Widget _menu() {
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Options',
      color: white,
      position: PopupMenuPosition.under,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        _menuItem('Edit', Icons.edit_outlined, AppColors.secondary, onEdit),
        _menuItem('Delete', Icons.delete_outline, red, onDelete),
      ],
      // Smaller than an icon button, so that the title keeps its place.
      child: const Padding(
        padding: EdgeInsets.fromLTRB(10, 0, 2, 8),
        child: Icon(Icons.more_vert, size: 24, color: grey),
      ),
    );
  }

  PopupMenuItem<VoidCallback> _menuItem(
    String text,
    IconData icon,
    Color color,
    VoidCallback action,
  ) {
    return PopupMenuItem(
      value: action,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          widthSpace10,
          CustomText.kText(text, size: 14, color: color),
        ],
      ),
    );
  }
}
