import 'package:bhumi_manthan/services/file_services.dart';
import 'package:bhumi_manthan/services/image_compress_service.dart';

import '../../../../utils/app_imports.dart';
import '../../helpers/form_helper.dart';
import '../add_property_screen/add_property_screen_controller.dart'
    show ApOption;
import '../add_property_screen/property_form_rules.dart' show trimDecimals;
import '../dashboard_screen/seller_dashboard_screen_controller.dart';
import '../my_projects_screen/my_projects_screen_controller.dart';

/// Adds a project, or edits one when its id is passed as route argument.
class AddProjectScreenController extends GetxController {
  static const launchStatuses = [
    'New Launch',
    'Pre Launch',
    'Under Construction',
    'Ready to Move',
  ];

  /// Required fields and their error messages, in screen order.
  static const _required = {
    'name': 'Project Name is required.',
    'state': 'Please select state.',
    'city': 'Please select city.',
    'location': 'Please select locality.',
  };

  final _api = ApiServices();

  /// Null while adding a new project.
  final int? projectId = Get.arguments is int ? Get.arguments as int : null;

  bool get isEditing => projectId != null;

  /// Text of every typed field, by API key.
  final Map<String, TextEditingController> text = {
    for (final name in const [
      'name',
      'builder_name',
      'configuration',
      'description',
      'starting_price',
      'price_label',
      'link',
      'sort_order',
    ])
      name: TextEditingController(),
  };

  /// Selected names of the state, city and location (locality).
  final selected = <String, String>{}.obs;

  final states = <ApOption>[].obs;
  final cities = <ApOption>[].obs;
  final isCitiesLoading = false.obs;
  List<String> savedLocalities = [];

  // Latest request numbers, so that slow old responses are ignored.
  int _cityRequest = 0;
  int _localityRequest = 0;

  late final Map<String, RxString> errors = {
    'image': ''.obs,
    for (final name in text.keys) name: ''.obs,
    for (final name in const ['state', 'city', 'location']) name: ''.obs,
    'launch_status': ''.obs,
  };

  /// Used to scroll to the first invalid field.
  late final Map<String, GlobalKey> fieldKeys = {
    for (final name in errors.keys) name: GlobalKey(),
  };

  final launchStatus = launchStatuses.first.obs;
  final isActive = true.obs;
  final image = Rxn<PreparedImage>();
  final savedImage = RxnString();

  final isLoading = false.obs;
  final loadError = ''.obs;
  final isSubmitting = false.obs;
  final uploadProgress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    text['sort_order']!.text = '0';
    loadForm();
  }

  Future<void> loadForm() async {
    isLoading(true);
    loadError('');
    final results = await Future.wait([
      _getData('/admin/states/all'),
      if (isEditing) _getData('/admin/projects/detail/$projectId'),
    ]);
    states.assignAll(
      JsonParser.parseList(results[0]?['states'], ApOption.fromJson),
    );
    final project = isEditing ? (results[1]?['project']) : null;
    if (states.isEmpty || (isEditing && project is! Map)) {
      loadError('Unable to load the project form.');
      isLoading(false);
      return;
    }
    if (project is Map) await _fillForm(project);
    isLoading(false);
  }

  /// The "data" object of a response. Null when the request fails.
  Future<Map?> _getData(String endPoint, {Map<String, String>? queries}) async {
    final res = await _api.get(endPoint, queries: queries, skipLocation: true);
    final data = res.success && res.data is Map ? res.data['data'] : null;
    return data is Map ? data : null;
  }

  Future<void> _fillForm(Map project) async {
    String valueOf(String name) => project[name]?.toString() ?? '';
    text.forEach((name, controller) => controller.text = valueOf(name));
    text['starting_price']!.text = trimDecimals(valueOf('starting_price'));
    if (valueOf('launch_status').isNotEmpty) {
      launchStatus(valueOf('launch_status'));
    }
    isActive(project['is_active'] == true || project['is_active'] == 1);
    savedImage.value = valueOf('image').isEmpty ? null : valueOf('image');

    // Older projects can have typed names that are not in the lists. They are
    // kept until the user selects another one.
    selected.assignAll({
      for (final name in const ['state', 'city', 'location'])
        name: valueOf(name),
    });
    cities.assignAll(await _getCities() ?? []);
    savedLocalities = await _fetchLocalities('', 'saved');
  }

  // --------------------------------------------------------------- location

  ApOption? _find(List<ApOption> options, String name) {
    final value = (selected[name] ?? '').trim().toLowerCase();
    return options.firstWhereOrNull((e) => e.name.toLowerCase() == value);
  }

  /// Cities of the selected state. Null when the request fails.
  Future<List<ApOption>?> _getCities() async {
    final state = _find(states, 'state');
    if (state == null) return [];
    final data = await _getData(
      '/admin/cities/all',
      queries: {'state': '${state.id}'},
    );
    return data == null
        ? null
        : JsonParser.parseList(data['cities'], ApOption.fromJson);
  }

  Future<void> selectState(String name) async {
    if (selected['state'] == name && cities.isNotEmpty) return;
    selected['state'] = name;
    selected.remove('city');
    selected.remove('location');
    errors['state']!('');
    cities.clear();
    savedLocalities = [];
    _localityRequest++;

    final request = ++_cityRequest;
    isCitiesLoading(true);
    final result = await _getCities();
    if (request != _cityRequest) return;
    isCitiesLoading(false);
    if (result == null) {
      // Lets the user pick the same state again to retry.
      selected.remove('state');
      AppToast.error('Unable to load cities. Please select state again.');
      return;
    }
    cities.assignAll(result);
  }

  Future<void> selectCity(String name) async {
    if (selected['city'] == name) return;
    selected['city'] = name;
    selected.remove('location');
    errors['city']!('');
    savedLocalities = [];

    final request = ++_localityRequest;
    final saved = await _fetchLocalities('', 'saved');
    if (request == _localityRequest) savedLocalities = saved;
  }

  void selectLocality(String name) {
    selected['location'] = name;
    errors['location']!('');
  }

  Future<List<String>> searchLocalities(String query) =>
      _fetchLocalities(query, 'online');

  Future<List<String>> _fetchLocalities(String query, String source) async {
    final city = _find(cities, 'city');
    if (city == null) return [];
    final data = await _getData(
      '/admin/localities',
      queries: {'city_id': '${city.id}', 'search': query, 'source': source},
    );
    final list = data?['localities'];
    if (list is! List) return [];
    return list.whereType<Map>().map((e) => '${e['name']}').toSet().toList();
  }

  // ------------------------------------------------------------------- form

  Future<void> pickImage() async {
    final file = await FileServices.pickImageFromGallery(maxSize: 1920);
    if (file == null) return;
    final images = await prepareUploadImages([file]);
    if (images.isEmpty) return;
    image.value = images.first;
    errors['image']!('');
  }

  /// Shows all field errors. Returns the first invalid field, or null when the
  /// form is valid.
  String? validate() {
    final found = {
      if (image.value == null && savedImage.value == null)
        'image': 'Project Image is required.',
      for (final MapEntry(:key, :value) in _required.entries)
        if ((text[key]?.text ?? selected[key] ?? '').trim().isEmpty) key: value,
    };
    errors.forEach((name, error) => error(found[name] ?? ''));
    return found.keys.firstOrNull;
  }

  Map<String, String> buildFields() => {
    for (final MapEntry(:key, :value) in text.entries) key: value.text.trim(),
    for (final name in const ['state', 'city', 'location'])
      name: selected[name] ?? '',
    'launch_status': launchStatus.value,
    'is_active': isActive.value ? '1' : '0',
  };

  /// True when the project is saved.
  Future<bool> submit() async {
    if (isSubmitting.value) return false;
    closeKeyboard();

    final invalid = validate();
    if (invalid != null) {
      AppToast.error(errors[invalid]!.value);
      scrollToField(fieldKeys[invalid]);
      return false;
    }

    final newImage = image.value;
    uploadProgress(0);
    isSubmitting(true);
    final res = await _api.multipartPost(
      isEditing ? '/admin/projects/update/$projectId' : '/admin/projects/add',
      fields: buildFields(),
      files: [
        if (newImage != null)
          MultipartFileItem(keyName: 'image', file: newImage.file),
      ],
      onProgress: (value) => uploadProgress(value),
    );
    isSubmitting(false);

    final data = res.data;
    if (!res.success || data is! Map || data['status'] != true) {
      AppToast.error(showServerErrors(data, errors));
      return false;
    }

    findController<MyProjectsScreenController>()?.refreshProjects();
    findController<SellerDashboardController>()?.getDashboard();
    AppToast.success(
      data['message']?.toString() ??
          'Project ${isEditing ? 'updated' : 'added'} successfully.',
    );
    return true;
  }

  void clearForm() {
    for (final controller in text.values) {
      controller.clear();
    }
    text['sort_order']!.text = '0';
    _cityRequest++;
    _localityRequest++;
    isCitiesLoading(false);
    selected.clear();
    cities.clear();
    savedLocalities = [];
    launchStatus(launchStatuses.first);
    isActive(true);
    image.value = null;
    for (final error in errors.values) {
      error('');
    }
  }

  @override
  void onClose() {
    for (final controller in text.values) {
      controller.dispose();
    }
    super.onClose();
  }
}
