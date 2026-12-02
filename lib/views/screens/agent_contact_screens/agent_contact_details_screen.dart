import 'package:bhumi_manthan/models/agent_number_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

class AgentContactDetailsScreen extends StatefulWidget {
  const AgentContactDetailsScreen({super.key});

  @override
  State<AgentContactDetailsScreen> createState() =>
      _AgentContactDetailsScreenState();
}

class _AgentContactDetailsScreenState extends State<AgentContactDetailsScreen> {
  final agent = Get.arguments as AgentNumerModel?;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Agent Details')),
      body: agent == null
          ? ApiErrorWidget()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Agent card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: theme.colorScheme.primary,
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          agent!.agentName ?? 'Agent',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Agent ID: ${agent!.agentId ?? '-'}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Contact Information',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _detailTile(
                    icon: Icons.phone,
                    title: 'Phone Number',
                    value: agent!.phone ?? '',
                  ),

                  _detailTile(
                    icon: Icons.email_outlined,
                    title: 'Email Address',
                    value: agent!.email ?? 'Not available',
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Request Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _detailTile(
                    icon: Icons.person_outline,
                    title: 'Requested By',
                    value: agent!.name ?? 'Not available',
                  ),

                  _detailTile(
                    icon: Icons.message_outlined,
                    title: 'Message',
                    value: agent!.message ?? 'No message',
                  ),

                  _detailTile(
                    icon: Icons.info_outline,
                    title: 'Status',
                    value: agent!.status?.toUpperCase() ?? 'UNKNOWN',
                  ),

                  if (agent!.createdAt != null)
                    _detailTile(
                      icon: Icons.calendar_today_outlined,
                      title: 'Request Date',
                      value: _formatDate(agent!.createdAt!),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _detailTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
