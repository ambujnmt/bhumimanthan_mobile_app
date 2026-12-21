import 'package:bhumi_manthan/views/seller_broker_app/models/seller_property_model.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/widgets/add_property_floating.dart';

import '../../../../utils/app_imports.dart';
import '../../widgets/seller_listing_card.dart';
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
                  padding: EdgeInsets.fromLTRB(
                    AppDimentions.defaultScreenPadding,
                    AppDimentions.defaultScreenPadding,
                    AppDimentions.defaultScreenPadding,
                    120,
                  ),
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
      floatingActionButton: CustomFloating(
        onTap: () => Get.toNamed(SellerRoutes.addPropertyScreen),
      ),
    );
  }

  Widget _propertyCard(SellerPropertyModel property) {
    return SellerListingCard(
      image: property.mainImage,
      badge: property.listingType,
      title: property.title,
      location: '${property.location}, ${property.city}',
      price:
          '₹${_formatPrice(property.price)}'
          '${property.listingType.toLowerCase() == 'rent' ? ' / month' : ''}',
      footerIcon: Icons.person_outline,
      footer:
          '${property.agentName ?? 'N/A'} • ${property.agentType ?? 'Agent'}',
      approvalStatus: property.approvalStatus,
      onEdit: () => controller.editProperty(property),
      onDelete: () => controller.deleteProperty(property),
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
