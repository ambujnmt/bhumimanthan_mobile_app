import 'dart:io';

import 'package:bhumi_manthan/services/file_services.dart';
import 'package:bhumi_manthan/services/image_compress_service.dart';
import 'package:path/path.dart' as p;

import '../../../../utils/app_imports.dart';
import '../../helpers/form_helper.dart';
import '../add_property_screen/add_property_screen_controller.dart'
    show ApOption;
import '../dashboard_screen/seller_dashboard_screen_controller.dart';
import '../my_events_screen/my_events_screen_controller.dart';

/// A choice from `/admin/events/options`.
typedef EventOption = ({String value, String label});

/// An event picture: either picked now ([file]) or already uploaded ([path]).
class EventImage {
  final PreparedImage? file;
  final String path;
  final String url;

  const EventImage.picked(PreparedImage this.file) : path = '', url = '';
  const EventImage.saved({required this.path, required this.url}) : file = null;
}

/// Adds an event, or edits one when its id is passed as route argument.
class AddEventScreenController extends GetxController {
  static const maxImageMb = 5;
  static const maxBrochureMb = 10;

  static const _textNames = [
    'title',
    'organizer_name',
    'brand_name',
    'contact_phone',
    'contact_email',
    'description',
    'location',
    'address',
    'map_url',
    'builders_attending',
    'highlight_other',
  ];

  static const _pickedNames = [
    'event_type',
    'event_date',
    'end_date',
    'start_time',
    'end_time',
    'state',
    'city',
    'expected_footfall',
    'property_id',
    'agent_id',
  ];

  /// Required fields and their names in the error message.
  static const _required = {
    'title': 'event title',
    'event_type': 'event type',
    'organizer_name': 'organizer / company name',
    'description': 'event description',
    'event_date': 'start date',
    'end_date': 'end date',
    'start_time': 'start time',
    'end_time': 'end time',
    'location': 'venue name',
    'address': 'full address',
    'state': 'state',
    'city': 'city',
    'expected_footfall': 'expected footfall',
    'builders_attending': 'builders / developers attending',
  };

  /// Fields that can be invalid, from top to bottom.
  static const _screenOrder = [
    'title',
    'event_type',
    'organizer_name',
    'contact_phone',
    'contact_email',
    'description',
    'event_date',
    'end_date',
    'start_time',
    'end_time',
    'location',
    'address',
    'state',
    'city',
    'expected_footfall',
    'builders_attending',
    'highlight_other',
    'property_id',
    'images',
    'confirm',
  ];

  final _api = ApiServices();

  /// Null while adding a new event.
  final int? eventId = Get.arguments is int ? Get.arguments as int : null;

  bool get isEditing => eventId != null;

  /// Text of every typed field, by API key.
  final Map<String, TextEditingController> text = {
    for (final name in _textNames) name: TextEditingController(),
  };

  /// Value of every dropdown and picker, by API key. Times are "HH:mm".
  final selected = <String, String>{}.obs;

  final Map<String, RxString> errors = {
    for (final name in [
      ..._textNames,
      ..._pickedNames,
      'images',
      'brochure',
      'confirm',
    ])
      name: ''.obs,
  };

  /// Used to scroll to the first invalid field.
  late final Map<String, GlobalKey> fieldKeys = {
    for (final name in errors.keys) name: GlobalKey(),
  };

  final types = <EventOption>[].obs;
  final footfalls = <EventOption>[].obs;
  final highlightOptions = <EventOption>[].obs;
  final properties = <EventOption>[].obs;
  int maxImages = 5;

  final states = <ApOption>[].obs;
  final cities = <ApOption>[].obs;
  final isCitiesLoading = false.obs;

  /// Latest request number, so that slow old responses are ignored.
  int _cityRequest = 0;

  final highlights = <String>[].obs;

  /// Where the event is shown: all, property or agent.
  final showOn = 'all'.obs;

  /// The first one is the banner.
  final images = <EventImage>[].obs;
  final brochure = Rxn<File>();
  final savedBrochure = ''.obs;
  bool _hadBrochure = false;

  final isActive = true.obs;
  late final isConfirmed = isEditing.obs;

  final isLoading = false.obs;
  final loadError = ''.obs;
  final isSubmitting = false.obs;
  final uploadProgress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    ever(isConfirmed, (value) {
      if (value) errors['confirm']!('');
    });
    loadForm();
  }

  // ---------------------------------------------------------------- loading

  Future<void> loadForm() async {
    isLoading(true);
    loadError('');
    final results = await Future.wait([
      _getData('/admin/events/options'),
      _getData('/admin/states/all'),
      if (isEditing) _getData('/admin/events/view/$eventId'),
    ]);
    if (results.contains(null)) {
      loadError('Unable to load the event form.');
      isLoading(false);
      return;
    }

    final options = results[0]!;
    types.assignAll(_optionsOf(options['types']));
    footfalls.assignAll(_optionsOf(options['footfalls']));
    highlightOptions.assignAll(_optionsOf(options['highlights']));
    properties.assignAll(_optionsOf(options['link_properties']));
    maxImages = int.tryParse('${options['max_images']}') ?? maxImages;
    states.assignAll(
      JsonParser.parseList(results[1]!['states'], ApOption.fromJson),
    );
    if (isEditing) {
      _fillForm(results[2]!);
      cities.assignAll(await _getCities() ?? []);
    }
    isLoading(false);
  }

  /// The "data" object of a response. Null when the request fails.
  Future<Map?> _getData(String endPoint, {Map<String, String>? queries}) async {
    final res = await _api.get(endPoint, queries: queries, skipLocation: true);
    final data = res.success && res.data is Map ? res.data['data'] : null;
    return data is Map ? data : null;
  }

  List<EventOption> _optionsOf(dynamic list) => [
    if (list is List)
      for (final item in list.whereType<Map>())
        (value: '${item['value']}', label: '${item['label']}'),
  ];

  void _fillForm(Map event) {
    String valueOf(String name) => event[name]?.toString() ?? '';
    String start(String value, int length) =>
        value.length > length ? value.substring(0, length) : value;

    text.forEach((name, controller) => controller.text = valueOf(name));
    selected.assignAll({
      for (final name in _pickedNames) name: valueOf(name),
      for (final name in const ['event_date', 'end_date'])
        name: start(valueOf(name), 10),
      for (final name in const ['start_time', 'end_time'])
        name: start(valueOf(name), 5),
    });
    final saved = event['highlights'];
    highlights.assignAll(saved is List ? saved.map((e) => '$e') : []);

    final propertyId = valueOf('property_id');
    showOn(
      propertyId.isNotEmpty
          ? 'property'
          : valueOf('agent_id').isNotEmpty
          ? 'agent'
          : 'all',
    );
    // The linked property may no longer be offered.
    if (propertyId.isNotEmpty &&
        properties.every((e) => e.value != propertyId)) {
      final property = event['property'];
      properties.add((
        value: propertyId,
        label: property is Map ? '${property['title']}' : '#$propertyId',
      ));
    }

    final savedImages = event['images'];
    images.assignAll([
      if (savedImages is List)
        for (final image in savedImages.whereType<Map>())
          EventImage.saved(path: '${image['path']}', url: '${image['url']}'),
    ]);
    savedBrochure(valueOf('brochure'));
    _hadBrochure = savedBrochure.isNotEmpty;
    isActive(event['is_active'] == true || event['is_active'] == 1);
  }

  /// Cities of the selected state. Null when the request fails.
  Future<List<ApOption>?> _getCities() async {
    final state = states.firstWhereOrNull((e) => e.name == selected['state']);
    if (state == null) return [];
    final data = await _getData(
      '/admin/cities/all',
      queries: {'state': '${state.id}'},
    );
    return data == null
        ? null
        : JsonParser.parseList(data['cities'], ApOption.fromJson);
  }

  // -------------------------------------------------------------- selection

  void select(String name, String value) {
    selected[name] = value;
    errors[name]?.call('');
    // The end date follows a later start date.
    if (name == 'event_date' &&
        (selected['end_date'] ?? '').compareTo(value) < 0) {
      select('end_date', value);
    }
  }

  Future<void> selectState(String name) async {
    if (selected['state'] == name && cities.isNotEmpty) return;
    select('state', name);
    selected.remove('city');
    cities.clear();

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

  void toggleHighlight(String value) {
    if (!highlights.remove(value)) highlights.add(value);
    errors['highlight_other']!('');
  }

  // ------------------------------------------------------------------ media

  Future<void> pickImages() async {
    final files = await FileServices.pickImagesFromGallery(maxSize: 1920);
    if (files.isEmpty) return;
    final free = maxImages - images.length;
    if (files.length > free) {
      AppToast.info('Only $free more image(s) allowed, extra images skipped.');
    }
    final prepared = await prepareUploadImages(
      files.take(free).toList(),
      maxKb: maxImageMb * 1024,
    );
    images.addAll(prepared.map(EventImage.picked));
    if (images.isNotEmpty) errors['images']!('');
  }

  void setBanner(EventImage image) {
    images.remove(image);
    images.insert(0, image);
  }

  Future<void> pickBrochure() async {
    final file = await FileServices.pickPdf();
    if (file == null) return;
    if (p.extension(file.path).toLowerCase() != '.pdf' ||
        await file.length() > maxBrochureMb * 1024 * 1024) {
      AppToast.error(
        'Brochure must be a PDF file of $maxBrochureMb MB or smaller.',
      );
      return;
    }
    brochure.value = file;
    errors['brochure']!('');
  }

  void removeBrochure() {
    brochure.value = null;
    savedBrochure('');
  }

  // ----------------------------------------------------------------- submit

  /// Digits of an Indian mobile number, without +91 or a leading 0.
  static String cleanPhone(String value) {
    var digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length > 10 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits.length > 10 ? digits.substring(0, 10) : digits;
  }

  String _valueOf(String name) =>
      text[name]?.text.trim() ?? selected[name] ?? '';

  /// Shows all field errors. Returns the first invalid field, or null when the
  /// form is valid.
  String? validate() {
    final found = <String, String>{
      for (final MapEntry(:key, :value) in _required.entries)
        if (_valueOf(key).isEmpty)
          key:
              'Please ${text.containsKey(key) ? 'enter' : 'select'} the '
              '$value.',
    };
    void check(String name, bool isInvalid, String message) {
      if (isInvalid) found.putIfAbsent(name, () => message);
    }

    final phone = cleanPhone(_valueOf('contact_phone'));
    check(
      'contact_phone',
      phone.isNotEmpty && !RegExp(r'^[6-9]\d{9}$').hasMatch(phone),
      'Enter a valid 10-digit mobile number (starting with 6, 7, 8 or 9).',
    );
    final email = _valueOf('contact_email');
    check(
      'contact_email',
      email.isNotEmpty &&
          !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email),
      'Enter a valid contact email address.',
    );

    // Both are "yyyy-MM-dd" / "HH:mm", so they compare as text.
    final startDate = _valueOf('event_date');
    final endDate = _valueOf('end_date');
    check(
      'end_date',
      endDate.compareTo(startDate) < 0,
      'End date must be the same as or after the start date.',
    );
    check(
      'end_time',
      startDate == endDate &&
          _valueOf('end_time').compareTo(_valueOf('start_time')) <= 0,
      'End time must be later than start time.',
    );
    check(
      'highlight_other',
      highlights.contains('others') && _valueOf('highlight_other').isEmpty,
      'Please specify the other highlight.',
    );
    check(
      'property_id',
      showOn.value == 'property' && _valueOf('property_id').isEmpty,
      'Please select the property to show this event on.',
    );
    check('images', images.isEmpty, 'Please upload at least one event image.');
    check(
      'confirm',
      !isConfirmed.value,
      'Please confirm that the event information is accurate.',
    );

    errors.forEach((name, error) => error(found[name] ?? ''));
    return _screenOrder.firstWhereOrNull(found.containsKey);
  }

  Map<String, String> buildFields() {
    var newImages = 0;
    return {
      for (final name in _textNames) name: _valueOf(name),
      for (final name in const [
        'event_type',
        'event_date',
        'end_date',
        'state',
        'city',
        'expected_footfall',
      ])
        name: _valueOf(name),
      'start_time': '${_valueOf('start_time')}:00',
      'end_time': '${_valueOf('end_time')}:00',
      'is_active': isActive.value ? '1' : '0',
      'show_on': showOn.value,
      if (showOn.value == 'property') 'property_id': _valueOf('property_id'),
      // Sellers and brokers can only link their own properties.
      if (showOn.value == 'agent')
        'agent_id': '${UserController.user.value?.id ?? _valueOf('agent_id')}',
      for (final (i, value) in highlights.indexed) 'highlights[$i]': value,
      for (final (i, image) in images.indexed)
        if (image.file == null) ...{
          'existing_images[$i]': image.path,
          'image_order[$i]': 'existing:${image.path}',
        } else
          'image_order[$i]': 'new:${newImages++}',
      if (_hadBrochure && savedBrochure.isEmpty && brochure.value == null)
        'remove_brochure': '1',
    };
  }

  /// True when the event is saved.
  Future<bool> submit() async {
    if (isSubmitting.value) return false;
    closeKeyboard();

    final invalid = validate();
    if (invalid != null) {
      AppToast.error(errors[invalid]!.value);
      scrollToField(fieldKeys[invalid]);
      return false;
    }

    final pdf = brochure.value;
    uploadProgress(0);
    isSubmitting(true);
    final res = await _api.multipartPost(
      isEditing ? '/admin/events/update/$eventId' : '/admin/events/add',
      fields: buildFields(),
      files: [
        for (final image in images)
          if (image.file case final picked?)
            MultipartFileItem(keyName: 'images[]', file: picked.file),
        if (pdf != null) MultipartFileItem(keyName: 'brochure', file: pdf),
      ],
      onProgress: (value) => uploadProgress(value),
    );
    isSubmitting(false);

    final data = res.data;
    if (!res.success || data is! Map || data['status'] != true) {
      AppToast.error(showServerErrors(data, errors));
      return false;
    }

    findController<MyEventsScreenController>()?.refreshEvents();
    findController<SellerDashboardController>()?.getDashboard();
    AppToast.success(
      data['message']?.toString() ??
          'Event ${isEditing ? 'updated' : 'added'} successfully.',
    );
    return true;
  }

  void clearForm() {
    for (final controller in text.values) {
      controller.clear();
    }
    _cityRequest++;
    isCitiesLoading(false);
    selected.clear();
    cities.clear();
    highlights.clear();
    showOn('all');
    images.clear();
    removeBrochure();
    isActive(true);
    isConfirmed(false);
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
