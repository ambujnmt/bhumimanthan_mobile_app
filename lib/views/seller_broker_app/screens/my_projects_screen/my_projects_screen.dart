import 'package:bhumi_manthan/views/seller_broker_app/models/seller_project_model.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/widgets/add_property_floating.dart';

import '../../../../utils/app_imports.dart';
import '../../helpers/form_helper.dart';
import '../../helpers/seller_listing.dart';
import '../../widgets/seller_listing_card.dart';
import 'my_projects_screen_controller.dart';

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen>
    with AutomaticKeepAliveClientMixin {
  late final MyProjectsScreenController controller;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    controller = Get.put(MyProjectsScreenController());
  }

  @override
  void dispose() {
    if (Get.isRegistered<MyProjectsScreenController>()) {
      Get.delete<MyProjectsScreenController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: CustomAppbar(
        title: 'My Projects',
        showLeading: false,
        scrollController: controller.scrollController,
      ),
      body: Obx(
        () => AppRefreshIndicator(
          onRefresh: controller.refreshProjects,
          child: controller.isLoading.value
              ? AppLoader.widget()
              : controller.errorMessage.value.isNotEmpty
              ? ApiErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.refreshProjects,
                )
              : controller.projects.isEmpty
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
                      controller.projects.length + (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.projects.length) {
                      return _paginationLoader();
                    }

                    final project = controller.projects[index];

                    return _projectCard(project);
                  },
                  separatorBuilder: (context, index) => heightSpace12,
                ),
        ),
      ),
      floatingActionButton: CustomFloating(
        text: 'Add Project',
        onTap: () => Get.toNamed(SellerRoutes.addProjectScreen),
      ),
    );
  }

  Widget _projectCard(SellerProjectModel project) {
    final builder = project.builderName.isEmpty
        ? 'Builder not available'
        : project.builderName;

    return SellerListingCard(
      image: project.image,
      badge: project.launchStatus.isEmpty ? 'Project' : project.launchStatus,
      title: project.name,
      location: [
        project.location,
        project.city,
        project.state,
      ].where((e) => e.isNotEmpty).join(', '),
      details: project.configuration,
      price: projectPrice(
        project.priceLabel ?? '',
        project.startingPrice ?? '',
      ),
      footerIcon: Icons.business_outlined,
      footer: '$builder • ${project.isActive ? 'Active' : 'Inactive'}',
      approvalStatus: project.approvalStatus,
      note: project.approvalNote,
      onTap: () => SellerListing.project.openDetails(project.id),
      onEdit: () => SellerListing.project.openEdit(project.id),
      onDelete: () => SellerListing.project.delete(project.id, project.name),
    );
  }

  Widget _paginationLoader() {
    return SizedBox(
      height: 300,
      child: Obx(() {
        if (controller.isMoreLoading.value) {
          return AppLoader.widget();
        }

        if (controller.paginationError.value.isNotEmpty) {
          return Center(
            child: TextButton(
              onPressed: () => controller.getProjects(),
              child: const Text('Retry loading more projects'),
            ),
          );
        }

        return const SizedBox(height: 10);
      }),
    );
  }
}
