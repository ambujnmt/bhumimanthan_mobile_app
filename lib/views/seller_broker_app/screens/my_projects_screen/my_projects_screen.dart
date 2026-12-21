import 'package:bhumi_manthan/views/seller_broker_app/models/seller_project_model.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/widgets/add_property_floating.dart';

import '../../../../utils/app_imports.dart';
import 'my_projects_screen_controller.dart';

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {
  late final MyProjectsScreenController controller;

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
    return Scaffold(
      appBar: CustomAppbar(title: 'My Projects', showLeading: false),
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
                  padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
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
      floatingActionButton: CustomFloating(text: 'Add Project'),
    );
  }

  Widget _projectCard(SellerProjectModel project) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        // Open project details screen.
        // Get.toNamed(
        //   AppRoutes.projectDetails,
        //   parameters: {'id': project.id.toString()},
        // );
      },
      child: AppContainer(
        clip: Clip.hardEdge,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project image
            Stack(
              children: [
                AppNetworkImage(
                  imgUrl: project.image,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),

                Positioned(
                  top: 12,
                  left: 12,
                  child: _badge(
                    project.launchStatus.isNotEmpty
                        ? project.launchStatus
                        : 'Project',
                    AppColors.primary,
                  ),
                ),

                Positioned(
                  top: 12,
                  right: 12,
                  child: _badge(
                    project.approvalStatus.toUpperCase(),
                    _approvalColor(project.approvalStatus),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Project name
                  Text(
                    project.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // Builder name
                  Row(
                    children: [
                      const Icon(
                        Icons.business_outlined,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          project.builderName.isEmpty
                              ? 'Builder not available'
                              : project.builderName,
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

                  const SizedBox(height: 7),

                  // Location
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${project.location}, ${project.city}, ${project.state}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Price
                  if (project.priceLabel != null &&
                      project.priceLabel!.isNotEmpty)
                    Text(
                      project.priceLabel!,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  else if (project.startingPrice != null &&
                      project.startingPrice!.isNotEmpty)
                    Text(
                      'Starting from ₹${project.startingPrice}',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  else
                    const Text(
                      'Price on request',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Configuration and launch status
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (project.configuration.isNotEmpty)
                        _feature(Icons.home_outlined, project.configuration),
                      if (project.launchStatus.isNotEmpty)
                        _feature(
                          Icons.rocket_launch_outlined,
                          project.launchStatus,
                        ),
                    ],
                  ),

                  Divider(height: 24, color: grey.shade200),

                  // Creator and active status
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
                          project.creator?.name ?? 'N/A',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Icon(
                        project.isActive ? Icons.check_circle : Icons.cancel,
                        size: 15,
                        color: project.isActive ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        project.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontSize: 11,
                          color: project.isActive ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),

                  if (project.approvalNote != null &&
                      project.approvalNote!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Note: ${project.approvalNote}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade700),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _approvalColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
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
