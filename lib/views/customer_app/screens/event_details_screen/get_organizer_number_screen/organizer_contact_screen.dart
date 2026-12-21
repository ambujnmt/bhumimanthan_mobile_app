import 'package:bhumi_manthan/views/customer_app/models/organizer_contact_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:intl/intl.dart';

class OrganizerContactScreen extends StatefulWidget {
  final EventOrganizerModel data;

  const OrganizerContactScreen({super.key, required this.data});

  @override
  State<OrganizerContactScreen> createState() => _OrganizerContactScreenState();
}

class _OrganizerContactScreenState extends State<OrganizerContactScreen> {
  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return '';

    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }

  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '';

    try {
      final parsed = DateFormat('HH:mm:ss').parse(time);
      return DateFormat('hh:mm a').format(parsed);
    } catch (_) {
      return time;
    }
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.data.contact;
    final theme = Theme.of(context);
    final phone = contact?.phone ?? '';

    return Scaffold(
      appBar: CustomAppbar(title: 'Organizer Details'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppContainer(
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Organizer contact details are available.',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Organizer Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _infoCard(
              context,
              children: [
                if (contact?.image != null && contact!.image!.isNotEmpty)
                  Center(
                    child: CircleAvatar(
                      radius: 38,
                      backgroundImage: NetworkImage(contact.image!),
                    ),
                  )
                else
                  Center(
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: theme.colorScheme.primary.withValues(
                        alpha: 0.1,
                      ),
                      child: Icon(
                        Icons.person_outline,
                        size: 40,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                Center(
                  child: Text(
                    contact?.name ?? 'Organizer',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                if (contact?.role?.isNotEmpty == true ||
                    contact?.brand?.isNotEmpty == true)
                  Center(
                    child: Text(
                      [
                        contact?.role,
                        contact?.brand,
                      ].where((e) => e != null && e.isNotEmpty).join(' • '),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                _detailRow(Icons.phone_outlined, 'Phone Number', phone),
                _detailRow(Icons.email_outlined, 'Email', contact?.email),
                _detailRow(Icons.location_city, 'City', contact?.city),
              ],
            ),

            const SizedBox(height: 24),

            // Success message
            const Text(
              'Event Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _infoCard(
              context,
              children: [
                _detailRow(Icons.event, 'Event Name', widget.data.title),
                _detailRow(
                  Icons.calendar_month,
                  'Date',
                  _formatDate(widget.data.eventDate),
                ),
                _detailRow(
                  Icons.access_time,
                  'Time',
                  '${_formatTime(widget.data.startTime)} - ${_formatTime(widget.data.endTime)}',
                ),
                _detailRow(
                  Icons.location_on_outlined,
                  'Location',
                  widget.data.location,
                ),
                _detailRow(Icons.map_outlined, 'Address', widget.data.address),
              ],
            ),

            heightSpace100,
          ],
        ),
      ),
      bottomNavigationBar: AppContainer(
        borderRadius: 0,
        border: Border(top: BorderSide(color: grey.shade300, width: 1.2)),
        padding: const EdgeInsets.all(AppDimentions.defaultScreenPadding),
        child: CustomButton(
          text: 'Call Organizer',
          onTap: () => makePhoneCall(widget.data.contact?.phone),
        ),
      ),
    );
  }

  Widget _infoCard(BuildContext context, {required List<Widget> children}) {
    return AppContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String? value) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
