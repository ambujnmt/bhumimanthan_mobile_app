import 'package:bhumi_manthan/helpers/app_dialog.dart';

import '../../../../utils/app_imports.dart';
import '../../models/seller_event_model.dart';
import '../dashboard_screen/seller_dashboard_screen_controller.dart';

class MyEventsScreenController extends GetxController {
  final events = <SellerEventModel>[].obs;

  final isLoading = false.obs;
  final isMoreLoading = false.obs;
  final errorMessage = ''.obs;
  final paginationError = ''.obs;

  final counts = <String, dynamic>{}.obs;

  final ScrollController scrollController = ScrollController();

  int currentPage = 1;
  int lastPage = 1;
  int totalEvents = 0;

  // currentPage is the next page to load.
  bool get hasMore => currentPage <= lastPage;

  @override
  void onInit() {
    super.onInit();

    scrollController.addListener(_onScroll);
    getEvents();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;

    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 300) {
      if (!isLoading.value && !isMoreLoading.value && hasMore) {
        getEvents();
      }
    }
  }

  Future<void> getEvents({bool refresh = false}) async {
    if (isLoading.value || isMoreLoading.value) return;

    if (refresh) {
      currentPage = 1;
      lastPage = 1;
      totalEvents = 0;
      events.clear();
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
        '/admin/events/all',
        queries: {'page': currentPage.toString(), 'per_page': '10'},
      );

      if (!response.success) {
        final message = 'Unable to load events.';

        if (requestedPage == 1) {
          errorMessage.value = message;
        } else {
          paginationError.value = message;
        }
        return;
      }

      final raw = response.data['data'];

      if (raw is! Map) {
        if (requestedPage == 1) {
          errorMessage.value = 'Invalid events response.';
        } else {
          paginationError.value = 'Invalid events response.';
        }
        return;
      }

      final data = Map<String, dynamic>.from(raw);

      final eventList = data['data'] is List
          ? data['data'] as List
          : <dynamic>[];

      final parsedEvents = eventList
          .whereType<Map>()
          .map((e) => SellerEventModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (requestedPage == 1) {
        events.assignAll(parsedEvents);
      } else {
        // Prevent duplicate records.
        final existingIds = events.map((e) => e.id).toSet();

        events.addAll(
          parsedEvents.where((event) => !existingIds.contains(event.id)),
        );
      }

      final paginationData = data['pagination'];

      if (paginationData is Map) {
        final pagination = EventPagination.fromJson(
          Map<String, dynamic>.from(paginationData),
        );

        currentPage = pagination.currentPage;
        lastPage = pagination.lastPage;
        totalEvents = pagination.total;
      } else {
        currentPage = _toInt(data['current_page']);
        lastPage = _toInt(data['last_page']);
        totalEvents = _toInt(data['total']);
      }

      // Next page number.
      currentPage++;

      if (data['counts'] is Map) {
        counts.assignAll(Map<String, dynamic>.from(data['counts']));
      }

      errorMessage.value = '';
      paginationError.value = '';
    } catch (e) {
      if (requestedPage == 1) {
        errorMessage.value = 'Something went wrong. Please try again.';
      } else {
        paginationError.value = 'Unable to load more events. Please retry.';
      }
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;

      // Automatically load more if the current content
      // does not fill the available screen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!isClosed &&
            scrollController.hasClients &&
            !isLoading.value &&
            !isMoreLoading.value &&
            hasMore &&
            scrollController.position.maxScrollExtent <=
                scrollController.position.pixels + 300) {
          getEvents();
        }
      });
    }
  }

  Future<void> refreshEvents() async {
    await getEvents(refresh: true);
  }

  void editEvent(SellerEventModel event) {
    Get.toNamed(SellerRoutes.addEventScreen, arguments: event.id);
  }

  Future<void> deleteEvent(SellerEventModel event) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Delete Event',
      message:
          'Are you sure you want to delete "${event.title}"? Its images and '
          'brochure will also be removed.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      negativeButtonColor: grey,
    );
    if (!isConfirmed) return;

    AppLoader.show(canClose: false);
    final res = await ApiServices().delete(
      '/admin/events/delete/${event.id}',
      payload: {},
    );
    await AppLoader.close();
    if (!res.success) {
      AppToast.error(getErrorMessageFromRes(res.data));
      return;
    }
    AppToast.success('Event deleted successfully.');
    // The user may have left this tab while waiting.
    if (!isClosed) refreshEvents();
    findController<SellerDashboardController>()?.getDashboard();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }
}

int _toInt(dynamic value) {
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
