import 'package:bhumi_manthan/views/customer_app/models/agent_number_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';

class AgentContactDetailsScreen extends StatelessWidget {
  final AgentNumberModel data;

  const AgentContactDetailsScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final agent = data.agent;

    if (agent == null) {
      return Scaffold(
        appBar: CustomAppbar(title: 'Agent Details'),
        body: ApiErrorWidget(),
      );
    }

    return Scaffold(
      appBar: CustomAppbar(title: 'Agent Details'),
      body: ListView(
        padding: const EdgeInsets.all(AppDimentions.defaultScreenPadding),
        children: [
          AgentCard(agent: agent),
          heightSpace15,
          CustomButton(
            text: 'Call Now',
            onTap: (agent.phone?.trim().isNotEmpty ?? false)
                ? () => makePhoneCall(agent.phone)
                : null,
          ),
          heightSpace20,
          CustomButton(
            text: 'Go Back',
            color: transparent,
            textColor: black,
            border: Border.all(color: AppColors.secondary, width: 1.5),
            onTap: Get.back,
          ),
        ],
      ),
    );
  }
}

class AgentCard extends StatelessWidget {
  final AgentNumberDetailsModel agent;

  const AgentCard({super.key, required this.agent});

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Icon(
              Icons.person_outline,
              color: AppColors.primary,
              size: 45,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText.kText(
                agent.name ?? 'Agent',
                size: 18,
                weight: FontWeight.w600,
              ),
              if (agent.verified == true) ...[
                widthSpace4,
                Icon(Icons.verified, color: AppColors.primary, size: 22),
              ],
            ],
          ),
          const SizedBox(height: 4),
          CustomText.kText(
            '${agent.type ?? 'Unknown'} • ${agent.experience ?? '0'} experience',
            color: Colors.blueGrey,
          ),
          const SizedBox(height: 4),
          CustomText.kText(
            agent.phone ?? 'Phone unavailable',
            weight: FontWeight.bold,
          ),
        ],
      ),
    );
  }
}
