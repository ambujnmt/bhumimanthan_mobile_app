import 'package:bhumi_manthan/views/customer_app/screens/event_details_screen/get_organizer_number_screen/organizer_contact_screen.dart';

import '../../../models/organizer_contact_model.dart';
import '../../../../../utils/app_imports.dart';

class OrganizerCard extends StatelessWidget {
  final EventOrganizerModel data;

  const OrganizerCard({super.key, required this.data});
  @override
  Widget build(BuildContext context) {
    final organizer = data.contact;
    final name = organizer?.name ?? 'Organizer';
    final phone = organizer?.phone ?? '';

    return AppContainer(
      child: InkWell(
        onTap: () => Get.to(() => OrganizerContactScreen(data: data)),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.1),
              child: Icon(
                Icons.person_outline,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    CustomText.kText(
                      phone,
                      size: 13,
                      color: Colors.grey.shade600,
                      weight: FontWeight.w600,
                    ),
                  ],
                ],
              ),
            ),

            if (phone.isNotEmpty)
              IconButton.filled(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(AppColors.primary),
                ),
                onPressed: () => makePhoneCall(organizer?.phone),
                icon: const Icon(Icons.call),
                tooltip: 'Call organizer',
              ),
          ],
        ),
      ),
    );
  }
}
