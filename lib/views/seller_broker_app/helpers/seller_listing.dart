import 'package:bhumi_manthan/helpers/app_dialog.dart';

import '../../../utils/app_imports.dart';
import '../screens/dashboard_screen/seller_dashboard_screen_controller.dart';
import '../screens/my_events_screen/my_events_screen_controller.dart';
import '../screens/my_projects_screen/my_projects_screen_controller.dart';
import '../screens/my_properties_screen/my_properties_screen_controller.dart';

/// The things a seller / broker can list, with their endpoints and screens.
enum SellerListing {
  property(
    label: 'Property',
    detailEndPoint: '/admin/properties/detail',
    dataKey: 'property',
    deleteEndPoint: '/admin/properties/delete',
    deleteNote: ' It moves to Trash and is hidden from the website.',
    detailsRoute: SellerRoutes.propertyDetailsScreen,
    editRoute: SellerRoutes.addPropertyScreen,
  ),
  project(
    label: 'Project',
    detailEndPoint: '/admin/projects/detail',
    dataKey: 'project',
    deleteEndPoint: '/admin/projects/delete',
    detailsRoute: SellerRoutes.projectDetailsScreen,
    editRoute: SellerRoutes.addProjectScreen,
  ),
  event(
    label: 'Event',
    detailEndPoint: '/admin/events/view',
    deleteEndPoint: '/admin/events/delete',
    deleteNote: ' Its images and brochure will also be removed.',
    detailsRoute: SellerRoutes.eventDetailsScreen,
    editRoute: SellerRoutes.addEventScreen,
  );

  const SellerListing({
    required this.label,
    required this.detailEndPoint,
    this.dataKey,
    required this.deleteEndPoint,
    this.deleteNote = '',
    required this.detailsRoute,
    required this.editRoute,
  });

  final String label;
  final String detailEndPoint;

  /// Key of the record inside the "data" object. Null when it is "data" itself.
  final String? dataKey;
  final String deleteEndPoint;
  final String deleteNote;
  final String detailsRoute;
  final String editRoute;

  Future<void>? openDetails(int id) =>
      Get.toNamed<void>(detailsRoute, arguments: id);

  Future<void>? openEdit(int id) => Get.toNamed<void>(editRoute, arguments: id);

  /// Asks for confirmation, deletes, and refreshes the list and the dashboard.
  /// True when it is deleted.
  Future<bool> delete(int id, String name) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Delete $label',
      message: 'Are you sure you want to delete "$name"?$deleteNote',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      negativeButtonColor: grey,
    );
    if (!isConfirmed) return false;

    AppLoader.show(canClose: false);
    final res = await ApiServices().delete('$deleteEndPoint/$id', payload: {});
    await AppLoader.close();
    if (!res.success) {
      AppToast.error(getErrorMessageFromRes(res.data));
      return false;
    }
    AppToast.success('$label deleted successfully.');

    // Not found when the user has left that tab.
    switch (this) {
      case property:
        findController<MyPropertiesScreenController>()?.refreshProperties();
      case project:
        findController<MyProjectsScreenController>()?.refreshProjects();
      case event:
        findController<MyEventsScreenController>()?.refreshEvents();
    }
    findController<SellerDashboardController>()?.getDashboard();
    return true;
  }
}
