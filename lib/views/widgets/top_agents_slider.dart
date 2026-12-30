import '../../utils/app_imports.dart';
import '../customer_app/models/nearby_agent_model.dart';

/// Horizontal cards of the top brokers and sellers, from "/agents/nearby".
/// Used on the home screen and the property details. Hidden when empty.
class TopAgentsSlider extends StatelessWidget {
  const TopAgentsSlider({
    super.key,
    required this.agents,
    this.title = 'Top Brokers & Sellers',
  });
  final List<AgentModel> agents;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (agents.isEmpty) return const SizedBox.shrink();

    return Obx(
      () => agents.isEmpty
          ? SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 20),
              child: SectionWidget(
                title: title,
                content: SizedBox(
                  height: 210,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimentions.defaultScreenPadding,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: agents.length,
                    separatorBuilder: (_, _) => widthSpace12,
                    itemBuilder: (context, index) {
                      final item = agents[index];
                      return GestureDetector(
                        onTap: () => Get.toNamed(
                          AppRoutes.brokerSellerDetailsScreen,
                          arguments: {'id': item.key},
                        ),
                        child: AppContainer(
                          width: 165,
                          border: Border.all(color: grey.shade200, width: 1.5),
                          child: Column(
                            children: [
                              AppContainer(
                                height: 70,
                                width: 70,
                                clip: Clip.hardEdge,
                                shape: BoxShape.circle,
                                padding: EdgeInsets.zero,
                                child: item.image == null
                                    ? Center(
                                        child: Icon(
                                          Icons.person_outline,
                                          size: 42,
                                          color: grey.shade700,
                                        ),
                                      )
                                    : AppNetworkImage(
                                        imgUrl: item.image,
                                        fit: BoxFit.cover,
                                      ),
                              ),

                              const SizedBox(height: 9),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      item.name ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  if (item.verified)
                                    const Padding(
                                      padding: EdgeInsets.only(left: 3),
                                      child: Icon(
                                        Icons.verified,
                                        color: Colors.blue,
                                        size: 15,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: grey.shade600,
                                  ),
                                  Text(
                                    item.cities.isEmpty
                                        ? ''
                                        : item.cities.first,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 15,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${item.ratingAvg} (${item.ratingCount})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 9),
                              CustomButton(
                                text: 'View Details',
                                height: 32,
                                textSize: 15,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
