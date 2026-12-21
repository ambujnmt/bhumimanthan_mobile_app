import 'package:bhumi_manthan/views/seller_broker_app/models/seller_property_model.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/widgets/add_property_floating.dart';

import '../../../../utils/app_imports.dart';
import 'my_properties_screen_controller.dart';

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  final controller = Get.put(MyPropertiesScreenController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: 'My Properties',
        showLeading: false,
        scrollController: controller.scrollController,
      ),
      body: Obx(
        () => AppRefreshIndicator(
          onRefresh: controller.refreshProperties,
          child: controller.isLoading.value
              ? AppLoader.widget()
              : controller.errorMessage.value.isNotEmpty
              ? ApiErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.refreshProperties,
                )
              : controller.properties.isEmpty
              ? NoDataAvailable()
              : ListView.separated(
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
                  itemCount:
                      controller.properties.length +
                      (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.properties.length) {
                      return _paginationLoader();
                    }

                    final property = controller.properties[index];

                    return _propertyCard(property);
                  },
                  separatorBuilder: (context, index) => heightSpace12,
                ),
        ),
      ),
      floatingActionButton: CustomFloating(),
    );
  }

  Widget _propertyCard(SellerPropertyModel property) {
    return InkWell(
      onTap: () {},
      child: AppContainer(
        padding: EdgeInsets.zero,
        clip: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppDimentions.boxRadiusXXS,
                            ),
                            child: AppNetworkImage(
                              imgUrl: property.mainImage,
                              height: 100,
                              width: 100,
                              fit: BoxFit.cover,
                            ),
                          ),

                          Positioned(
                            top: 8,
                            left: 8,
                            child: _badge(
                              property.listingType,
                              AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      widthSpace10,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              property.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // const SizedBox(height: 8),

                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${property.location}, ${property.city}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // const SizedBox(height: 12),
                            Text(
                              '₹${_formatPrice(property.price)}'
                              '${property.listingType.toLowerCase() == 'rent' ? ' / month' : ''}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Divider(height: 24, color: grey.shade200),

                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 17,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${property.agentName ?? 'N/A'}'
                          ' • ${property.agentType ?? 'Agent'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Icon(
                        property.approvalStatus == 'approved'
                            ? Icons.check_circle
                            : Icons.info_outline,
                        size: 15,
                        color: property.approvalStatus == 'approved'
                            ? Colors.green
                            : grey,
                      ),
                      const SizedBox(width: 4),
                      CustomText.kText(
                        property.approvalStatus.toUpperCase(),
                        size: 11,
                        color: property.approvalStatus == 'approved'
                            ? Colors.green
                            : grey,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return AppContainer(
      borderRadius: AppDimentions.boxRadiusXXS,
      color: AppColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _paginationLoader() {
    return SizedBox(
      height: 300,
      child: Obx(() {
        if (controller.isMoreLoading.value) {
          return AppLoader.widget();
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: TextButton(
                onPressed: () => controller.getProperties(),
                child: const Text('Retry loading more'),
              ),
            ),
          );
        }

        return const SizedBox(height: 10);
      }),
    );
  }

  String _formatPrice(String price) {
    final value = double.tryParse(price);
    if (value == null) return price;

    return value.toStringAsFixed(0);
  }
}
