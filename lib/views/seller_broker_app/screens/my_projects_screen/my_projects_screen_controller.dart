import 'package:bhumi_manthan/helpers/app_dialog.dart';

import '../../../../utils/app_imports.dart';
import '../../models/seller_project_model.dart';
import '../dashboard_screen/seller_dashboard_screen_controller.dart';

class MyProjectsScreenController extends GetxController {
  final projects = <SellerProjectModel>[].obs;

  final isLoading = false.obs;
  final isMoreLoading = false.obs;
  final errorMessage = ''.obs;
  final paginationError = ''.obs;

  final ScrollController scrollController = ScrollController();

  int currentPage = 1;
  int lastPage = 1;
  int totalProjects = 0;

  bool get hasMore => currentPage <= lastPage;

  @override
  void onInit() {
    super.onInit();

    scrollController.addListener(_onScroll);
    getProjects();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;

    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 300) {
      if (!isLoading.value && !isMoreLoading.value && hasMore) {
        getProjects();
      }
    }
  }

  Future<void> getProjects({bool refresh = false}) async {
    if (isLoading.value || isMoreLoading.value) return;

    if (refresh) {
      currentPage = 1;
      lastPage = 1;
      totalProjects = 0;
      projects.clear();
      errorMessage.value = '';
      paginationError.value = '';
    }

    final requestedPage = currentPage;

    if (requestedPage == 1) {
      isLoading.value = true;
    } else {
      isMoreLoading.value = true;
      paginationError.value = '';
    }

    try {
      final response = await ApiServices().get(
        '/admin/projects/all',
        queries: {'page': currentPage.toString(), 'per_page': '10'},
      );

      if (!response.success) {
        if (requestedPage == 1) {
          errorMessage.value = 'Unable to load projects.';
        } else {
          paginationError.value = 'Unable to load more projects.';
        }
        return;
      }

      final raw = response.data['data'];

      if (raw is! Map) {
        if (requestedPage == 1) {
          errorMessage.value = 'Invalid projects response.';
        } else {
          paginationError.value = 'Invalid projects response.';
        }
        return;
      }

      final data = Map<String, dynamic>.from(raw);

      final projectList = data['projects'] is List
          ? data['projects'] as List
          : <dynamic>[];

      final parsedProjects = projectList
          .whereType<Map>()
          .map((e) => SellerProjectModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (requestedPage == 1) {
        projects.assignAll(parsedProjects);
      } else {
        final existingIds = projects.map((e) => e.id).toSet();

        projects.addAll(
          parsedProjects.where((project) => !existingIds.contains(project.id)),
        );
      }

      final paginationData = data['pagination'];

      if (paginationData is Map) {
        final pagination = Map<String, dynamic>.from(paginationData);

        currentPage =
            int.tryParse('${pagination['current_page']}') ?? requestedPage;

        lastPage = int.tryParse('${pagination['last_page']}') ?? requestedPage;

        totalProjects = int.tryParse('${pagination['total']}') ?? 0;
      } else {
        currentPage = requestedPage;
        lastPage = requestedPage;
      }

      // Set the next page for the next API request.
      currentPage++;

      errorMessage.value = '';
      paginationError.value = '';
    } catch (e) {
      if (requestedPage == 1) {
        errorMessage.value = 'Something went wrong. Please try again.';
      } else {
        paginationError.value = 'Unable to load more projects. Please retry.';
      }
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;

      // Load another page if the list is not scrollable yet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!isClosed &&
            scrollController.hasClients &&
            !isLoading.value &&
            !isMoreLoading.value &&
            paginationError.value.isEmpty &&
            hasMore &&
            scrollController.position.maxScrollExtent <=
                scrollController.position.pixels + 300) {
          getProjects();
        }
      });
    }
  }

  Future<void> refreshProjects() async {
    await getProjects(refresh: true);
  }

  void editProject(SellerProjectModel project) {
    Get.toNamed(SellerRoutes.addProjectScreen, arguments: project.id);
  }

  Future<void> deleteProject(SellerProjectModel project) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Delete Project',
      message: 'Are you sure you want to delete "${project.name}"?',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      negativeButtonColor: grey,
    );
    if (!isConfirmed) return;

    AppLoader.show(canClose: false);
    final res = await ApiServices().delete(
      '/admin/projects/delete/${project.id}',
      payload: {},
    );
    await AppLoader.close();
    if (!res.success) {
      AppToast.error(getErrorMessageFromRes(res.data));
      return;
    }
    AppToast.success('Project deleted successfully.');
    // The user may have left this tab while waiting.
    if (!isClosed) refreshProjects();
    findController<SellerDashboardController>()?.getDashboard();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }
}
