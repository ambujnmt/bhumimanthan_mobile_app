import 'dart:io';

import 'package:bhumi_manthan/services/file_services.dart';
import 'package:bhumi_manthan/services/image_compress_service.dart';
import 'package:bhumi_manthan/views/seller_broker_app/helpers/form_helper.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/seller_dashboard_screen_controller.dart';
import 'package:bhumi_manthan/views/seller_broker_app/screens/my_properties_screen/my_properties_screen_controller.dart';
import 'package:path/path.dart' as p;

import '../../../../utils/app_imports.dart';
import 'property_form_rules.dart';

class ApOption {
  final int id;
  final String name;
  final String slug;
  final List<ApOption> children;

  const ApOption({
    required this.id,
    required this.name,
    this.slug = '',
    this.children = const [],
  });

  factory ApOption.fromJson(Map<String, dynamic> json) => ApOption(
    id: int.parse('${json['id']}'),
    name: json['name'].toString(),
    slug: json['slug']?.toString() ?? '',
    children: JsonParser.parseList(json['children'], ApOption.fromJson),
  );
}

enum GeoStatus { idle, loading, found, error }

/// Adds a property, or edits one when its id is passed as route argument.
class AddPropertyScreenController extends GetxController {
  static const minGalleryImages = 4;
  static const maxVideoMb = 30;

  /// Same list, limits and order as the website form.
  static const amenityOptions = [
    'Lift',
    'Power Backup',
    'Parking',
    'Visitor Parking',
    '24x7 Security',
    'CCTV',
    'Gated Community',
    'Intercom',
    'Gym',
    'Swimming Pool',
    'Club House',
    'Children Play Area',
    'Garden / Park',
    'Jogging Track',
    'Indoor Games',
    'Community Hall',
    '24x7 Water Supply',
    'Rain Water Harvesting',
    'Fire Safety',
    'Wi-Fi',
  ];
  static const maxAmenities = 40;
  static const maxAmenityLength = 60;

  static const _seoFields = [
    'slug',
    'meta_title',
    'meta_description',
    'meta_keywords',
  ];

  static const _savedImageNames = [
    'main_image',
    'floor_plan_image',
    'agent_image',
    'image_2',
    'image_3',
  ];

  final _api = ApiServices();

  /// Null while adding a new property.
  final int? propertyId = Get.arguments is int ? Get.arguments as int : null;

  bool get isEditing => propertyId != null;

  /// The property as it was loaded for editing.
  Map<String, dynamic> _property = {};
  String _loadedDescription = '';

  /// Text of every typed field, by API key.
  final Map<String, TextEditingController> text = {
    for (final section in apSections)
      for (final field in section.fields)
        if (field.type != ApFieldType.select)
          field.name: TextEditingController(),
    for (final field in apEditLocationFields)
      field.name: TextEditingController(),
    'rera_number': TextEditingController(),
    for (final name in _seoFields) name: TextEditingController(),
    'video_url': TextEditingController(),
  };

  /// Value of every dropdown and picker, by API key.
  final selected = <String, String>{}.obs;

  final Map<String, RxString> errors = {
    for (final section in apSections)
      for (final field in section.fields) field.name: ''.obs,
    for (final field in apEditLocationFields) field.name: ''.obs,
    for (final name in const [
      'category_id',
      'sub_category_id',
      'state',
      'city',
      'location',
      'rera_number',
      'main_image',
      'gallery_images',
      'video_url',
    ])
      name: ''.obs,
  };

  /// Used to scroll to the first invalid field.
  late final Map<String, GlobalKey> fieldKeys = {
    for (final name in errors.keys) name: GlobalKey(),
  };

  final rules = PropertyFormRules.resolve().obs;

  final categories = <ApOption>[].obs;
  final category = Rxn<ApOption>();
  final subCategory = Rxn<ApOption>();

  final states = <ApOption>[].obs;
  final cities = <ApOption>[].obs;
  final isCitiesLoading = false.obs;
  List<String> savedLocalities = [];

  final latitude = ''.obs;
  final longitude = ''.obs;
  final geoStatus = GeoStatus.idle.obs;

  final agentVerified = true.obs;
  final isFeatured = false.obs;
  final isLuxury = false.obs;

  final mainImage = Rxn<PreparedImage>();
  final galleryImages = <PreparedImage>[].obs;
  final floorPlanImage = Rxn<PreparedImage>();
  final agentImage = Rxn<PreparedImage>();

  /// Already uploaded pictures (URLs) of the property being edited.
  final savedImages = <String, String>{}.obs;
  final savedGallery = <String>[].obs;
  final _removedImages = <String>{};

  int get galleryCount => savedGallery.length + galleryImages.length;

  /// Ticked and added amenities, in the order they were chosen.
  final amenities = <String>[].obs;
  final customAmenity = TextEditingController();
  final amenityError = ''.obs;

  /// Amenities typed by the user that are not in [amenityOptions].
  List<String> get customAmenities => amenities
      .where((e) => !amenityOptions.any((option) => _isSameAmenity(option, e)))
      .toList();

  final useVideoLink = false.obs;
  final videoFile = Rxn<File>();
  final hasSavedVideoFile = false.obs;
  final hasSavedVideoUrl = false.obs;

  final isLoading = false.obs;
  final loadError = ''.obs;
  final isSubmitting = false.obs;
  final uploadProgress = 0.0.obs;

  /// Set when the seller cannot add more listings.
  final quotaMessage = ''.obs;

  // Latest request numbers, so that slow old responses are ignored.
  int _cityRequest = 0;
  int _localityRequest = 0;
  int _geoRequest = 0;

  @override
  void onInit() {
    super.onInit();
    _setDefaults();
    loadOptions();
    if (!isEditing) _loadQuota();
  }

  void _setDefaults() {
    selected.assignAll({
      'listing_type': 'Sale',
      'status': 'Ready to Move',
      'agent_type': 'Broker',
    });
  }

  // ---------------------------------------------------------------- loading

  Future<void> loadOptions() async {
    isLoading(true);
    loadError('');
    final propertyRequest = isEditing
        ? _api.get('/admin/properties/detail/$propertyId', skipLocation: true)
        : null;
    final results = await Future.wait([
      _getOptions('/property-categories', 'categories'),
      _getOptions('/admin/states/all', 'states'),
    ]);
    final propertyRes = await propertyRequest;
    final property = propertyRes == null
        ? null
        : _dataOf(propertyRes)?['property'];

    if (results.any((e) => e == null || e.isEmpty) ||
        (isEditing && property is! Map)) {
      loadError('Unable to load the property form.');
      isLoading(false);
      return;
    }
    categories.assignAll(results[0]!);
    states.assignAll(results[1]!);
    if (property is Map) await _fillForm(Map<String, dynamic>.from(property));
    isLoading(false);
  }

  Future<void> _fillForm(Map<String, dynamic> property) async {
    _property = property;
    String valueOf(String name) => property[name]?.toString() ?? '';

    text.forEach((name, controller) => controller.text = valueOf(name));
    for (final section in apSections) {
      for (final field in section.fields) {
        switch (field.type) {
          case ApFieldType.select:
            selected[field.name] = valueOf(field.name);
          case ApFieldType.number || ApFieldType.amount:
            text[field.name]!.text = trimDecimals(valueOf(field.name));
          default:
        }
      }
    }
    _loadedDescription = descriptionToText(valueOf('description'));
    text['description']!.text = _loadedDescription;
    text['rera_number']!.text = sanitizeRera(valueOf('rera_number')).trim();

    category.value = categories.firstWhereOrNull(
      (e) => '${e.id}' == valueOf('category_id'),
    );
    subCategory.value = category.value?.children.firstWhereOrNull(
      (e) => '${e.id}' == valueOf('sub_category_id'),
    );
    _syncRules();

    bool isOn(String name) => property[name] == true || property[name] == 1;
    agentVerified(isOn('agent_verified'));
    isFeatured(isOn('is_featured'));
    isLuxury(isOn('is_luxury'));

    savedImages.assignAll({
      for (final name in _savedImageNames)
        if (valueOf(name).isNotEmpty) name: valueOf(name),
    });
    final gallery = property['gallery_images'];
    savedGallery.assignAll(gallery is List ? gallery.map((e) => '$e') : []);

    amenities.assignAll(_parseAmenities(property['amenities']));

    hasSavedVideoFile(valueOf('video_file').isNotEmpty);
    hasSavedVideoUrl(valueOf('video_url').isNotEmpty);
    useVideoLink(hasSavedVideoUrl.value);

    // Set directly, so that the saved coordinates are kept.
    for (final name in const ['state', 'city', 'location']) {
      selected[name] = valueOf(name);
    }
    latitude(valueOf('latitude'));
    longitude(valueOf('longitude'));

    final state = states.firstWhereOrNull((e) => e.name == selected['state']);
    if (state == null) return;
    cities.assignAll(await _getCities(state) ?? []);
    savedLocalities = await _fetchLocalities('', 'saved');
  }

  Future<List<ApOption>?> _getCities(ApOption state) => _getOptions(
    '/admin/cities/all',
    'cities',
    queries: {'state': '${state.id}'},
  );

  /// Null when the request fails.
  Future<List<ApOption>?> _getOptions(
    String endPoint,
    String key, {
    Map<String, String>? queries,
  }) async {
    final res = await _api.get(endPoint, queries: queries, skipLocation: true);
    final data = _dataOf(res);
    return data == null
        ? null
        : JsonParser.parseList(data[key], ApOption.fromJson);
  }

  Map? _dataOf(ApiRes res) {
    if (!res.success || res.data is! Map) return null;
    final data = res.data['data'];
    return data is Map ? data : null;
  }

  Future<void> _loadQuota() async {
    final res = await _api.get('/profile', skipLocation: true);
    final user = _dataOf(res)?['user'];
    final quota = user is Map ? user['listing_quota'] : null;
    if (quota is! Map || quota['unlimited'] == true || quota['limit'] == null) {
      return;
    }
    final remaining = num.tryParse('${quota['remaining']}') ?? 0;
    if (remaining > 0) return;

    final plan = quota['plan_name'] ?? 'Your plan';
    quotaMessage.value = quota['plan_expired'] == true
        ? '$plan expired on ${quota['plan_expires_at']}. Renew your plan to '
              'add new properties.'
        : 'You have used ${quota['used']} of ${quota['limit']} listings. Buy '
              'a plan or contact admin to add more properties.';
  }

  // -------------------------------------------------------------- selection

  void selectCategory(int id) {
    if (category.value?.id == id) return;
    category.value = categories.firstWhereOrNull((e) => e.id == id);
    subCategory.value = null;
    _syncRules();
  }

  void selectSubCategory(int id) {
    subCategory.value = category.value?.children.firstWhereOrNull(
      (e) => e.id == id,
    );
    _syncRules();
  }

  void selectOption(String name, String value) {
    selected[name] = value;
    errors[name]?.call('');
    if (name == 'listing_type') _syncRules();
  }

  void _syncRules() {
    final next = PropertyFormRules.resolve(
      categorySlug: category.value?.slug ?? '',
      subSlug: subCategory.value?.slug ?? '',
      listingType: selected['listing_type'] ?? '',
    );
    selected['listing_type'] = next.listingType;
    final status = selected['status'] ?? '';
    if (status.isNotEmpty && !next.statusOptions.contains(status)) {
      selected['status'] = next.statusOptions.first;
    }
    for (final error in errors.values) {
      error('');
    }
    rules.value = next;
  }

  Future<void> selectState(String name) async {
    if (selected['state'] == name && cities.isNotEmpty) return;
    selected['state'] = name;
    errors['state']!('');
    _clearCity();

    final state = states.firstWhereOrNull((e) => e.name == name);
    if (state == null) return;

    final request = ++_cityRequest;
    isCitiesLoading(true);
    final result = await _getCities(state);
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

  void _clearCity() {
    cities.clear();
    selected.remove('city');
    selected.remove('location');
    savedLocalities = [];
    _localityRequest++;
    _updateCoordinates();
  }

  Future<void> selectCity(String name) async {
    if (selected['city'] == name) return;
    selected['city'] = name;
    selected.remove('location');
    errors['city']!('');
    savedLocalities = [];
    _updateCoordinates();

    final request = ++_localityRequest;
    final saved = await _fetchLocalities('', 'saved');
    if (request == _localityRequest) savedLocalities = saved;
  }

  void selectLocality(String name) {
    selected['location'] = name;
    errors['location']!('');
    _updateCoordinates();
  }

  Future<List<String>> searchLocalities(String query) =>
      _fetchLocalities(query, 'online');

  Future<List<String>> _fetchLocalities(String query, String source) async {
    final city = cities.firstWhereOrNull((e) => e.name == selected['city']);
    if (city == null) return [];
    final res = await _api.get(
      '/admin/localities',
      queries: {'city_id': '${city.id}', 'search': query, 'source': source},
      skipLocation: true,
    );
    final list = _dataOf(res)?['localities'];
    if (list is! List) return [];
    return list.whereType<Map>().map((e) => '${e['name']}').toSet().toList();
  }

  Future<void> _updateCoordinates() async {
    final request = ++_geoRequest;
    latitude('');
    longitude('');
    final city = selected['city'] ?? '';
    if (city.isEmpty) {
      geoStatus(GeoStatus.idle);
      return;
    }
    geoStatus(GeoStatus.loading);
    final res = await _api.get(
      '/admin/properties/geocode',
      queries: {
        'location': selected['location'] ?? '',
        'city': city,
        'state': selected['state'] ?? '',
      },
      skipLocation: true,
    );
    if (request != _geoRequest) return;
    final data = _dataOf(res);
    if (data?['latitude'] == null || data?['longitude'] == null) {
      geoStatus(GeoStatus.error);
      return;
    }
    latitude('${data!['latitude']}');
    longitude('${data['longitude']}');
    geoStatus(GeoStatus.found);
  }

  // -------------------------------------------------------------- amenities

  static bool _isSameAmenity(String a, String b) =>
      a.trim().toLowerCase() == b.trim().toLowerCase();

  bool hasAmenity(String name) => amenities.any((e) => _isSameAmenity(e, name));

  /// Accepts a list of names or of {name}/{title} maps, or that list as JSON.
  static List<String> _parseAmenities(dynamic value) {
    if (value is String && value.trim().startsWith('[')) {
      try {
        value = jsonDecode(value);
      } catch (_) {}
    }
    final result = <String>[];
    if (value is! List) return result;
    for (final item in value) {
      final name =
          '${item is Map ? item['name'] ?? item['title'] ?? '' : item ?? ''}'
              .trim();
      if (name.isNotEmpty && !result.any((e) => _isSameAmenity(e, name))) {
        result.add(name);
      }
    }
    return result;
  }

  void toggleAmenity(String name) {
    amenityError('');
    if (hasAmenity(name)) {
      amenities.removeWhere((e) => _isSameAmenity(e, name));
    } else if (amenities.length >= maxAmenities) {
      amenityError('Max $maxAmenities amenities.');
    } else {
      amenities.add(name);
    }
  }

  void addCustomAmenity() {
    final name = customAmenity.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (name.isEmpty) return;
    if (name.length > maxAmenityLength) {
      amenityError('Max $maxAmenityLength characters.');
    } else if (hasAmenity(name)) {
      amenityError('Already added.');
    } else if (amenities.length >= maxAmenities) {
      amenityError('Max $maxAmenities amenities.');
    } else {
      // A typed listed amenity is saved with the listed spelling.
      amenities.add(
        amenityOptions.firstWhereOrNull((e) => _isSameAmenity(e, name)) ?? name,
      );
      customAmenity.clear();
      amenityError('');
    }
  }

  /// Sent like the website does: an empty value clears the saved amenities.
  Map<String, String> _amenityFields() => amenities.isEmpty
      ? {'amenities': ''}
      : {for (final (i, name) in amenities.indexed) 'amenities[$i]': name};

  // ------------------------------------------------------------------ media

  Future<void> pickImage(Rxn<PreparedImage> target) async {
    final file = await FileServices.pickImageFromGallery(maxSize: 1920);
    if (file == null) return;
    final images = await prepareUploadImages([file]);
    if (images.isEmpty) return;
    target.value = images.first;
    // A new picture replaces the removed one.
    if (identical(target, floorPlanImage)) {
      _removedImages.remove('floor_plan_image');
    }
    if (identical(target, agentImage)) _removedImages.remove('agent_image');
    if (identical(target, mainImage)) errors['main_image']!('');
  }

  Future<void> pickGalleryImages() async {
    final files = await FileServices.pickImagesFromGallery(maxSize: 1920);
    if (files.isEmpty) return;
    galleryImages.addAll(await prepareUploadImages(files));
    if (galleryCount >= minGalleryImages) {
      errors['gallery_images']!('');
    }
  }

  void removeSavedImage(String name) {
    savedImages.remove(name);
    _removedImages.add(name);
  }

  Future<void> pickVideo() async {
    final file = await FileServices.pickVideoFromGallery();
    if (file == null) return;
    if (!const [
      '.mp4',
      '.webm',
      '.mov',
    ].contains(p.extension(file.path).toLowerCase())) {
      AppToast.error('Upload an MP4, WEBM or MOV video.');
      return;
    }
    if (await file.length() > maxVideoMb * 1024 * 1024) {
      AppToast.error('Video must be $maxVideoMb MB or smaller.');
      return;
    }
    videoFile.value = file;
  }

  // ----------------------------------------------------------------- submit

  String _valueOf(ApField field) => field.type == ApFieldType.select
      ? selected[field.name] ?? ''
      : text[field.name]!.text.trim();

  /// Shows all field errors. Returns the first invalid field, or null when the
  /// form is valid.
  String? validate() {
    final found = <String, String>{};

    void check(String name, bool isInvalid, String message) {
      if (isInvalid) found[name] = message;
    }

    check('category_id', category.value == null, 'Please select category.');
    check(
      'sub_category_id',
      subCategory.value == null,
      'Please select property type.',
    );

    final current = rules.value;
    for (final section in apSections) {
      for (final field in section.fields) {
        if (!current.isVisible(field.name) || !current.isRequired(field)) {
          continue;
        }
        check(
          field.name,
          _valueOf(field).isEmpty,
          '${current.labelFor(field)} is required.',
        );
      }
      if (section.title == apLocationSection) {
        for (final (name, label) in const [
          ('state', 'state'),
          ('city', 'city'),
          ('location', 'locality / sector'),
        ]) {
          check(name, (selected[name] ?? '').isEmpty, 'Please select $label.');
        }
        final rera = reraError(text['rera_number']!.text);
        check('rera_number', rera.isNotEmpty, rera);
      }
    }

    check(
      'main_image',
      mainImage.value == null && !savedImages.containsKey('main_image'),
      'Main Property Image is required.',
    );
    check(
      'gallery_images',
      galleryCount < minGalleryImages,
      'Please upload at least $minGalleryImages More Images '
          '($galleryCount added).',
    );

    final videoUrl = text['video_url']!.text.trim();
    if (useVideoLink.value && videoUrl.isNotEmpty) {
      final uri = Uri.tryParse(videoUrl);
      check(
        'video_url',
        uri == null ||
            !['http', 'https'].contains(uri.scheme) ||
            uri.host.isEmpty,
        'Enter a link starting with http or https.',
      );
    }

    errors.forEach((name, error) => error(found[name] ?? ''));
    return found.keys.firstOrNull;
  }

  Map<String, String> buildFields() {
    final current = rules.value;
    final description = text['description']!.text.trim();
    final videoUrl = text['video_url']!.text.trim();
    return {
      // Hidden fields are sent empty, like the website does.
      for (final section in apSections)
        for (final field in section.fields)
          field.name: current.isVisible(field.name) ? _valueOf(field) : '',
      // An untouched description keeps the formatting made on the website.
      'description': isEditing && description == _loadedDescription
          ? _property['description']?.toString() ?? ''
          : descriptionToHtml(description),
      'category_id': '${category.value!.id}',
      'sub_category_id': '${subCategory.value!.id}',
      for (final name in const ['state', 'city', 'location'])
        name: selected[name] ?? '',
      'latitude': latitude.value,
      'longitude': longitude.value,
      'rera_number': text['rera_number']!.text.trim(),
      for (final name in _seoFields) name: text[name]!.text.trim(),
      'slug': slugify(text['slug']!.text),
      'badge': _property['badge']?.toString() ?? '',
      'agent_verified': agentVerified.value ? '1' : '0',
      'is_featured': isFeatured.value ? '1' : '0',
      'is_luxury': isLuxury.value ? '1' : '0',
      ..._amenityFields(),
      if (isEditing)
        ..._editFields(videoUrl)
      else if (useVideoLink.value && videoUrl.isNotEmpty)
        'video_url': videoUrl,
    };
  }

  Map<String, String> _editFields(String videoUrl) {
    final savedUrl = _property['video_url']?.toString() ?? '';
    final hasNewFile = !useVideoLink.value && videoFile.value != null;
    final hasLink = useVideoLink.value && videoUrl.isNotEmpty;
    final isFileRemoved =
        _property['video_file'] != null && !hasSavedVideoFile.value;
    final isLinkRemoved = useVideoLink.value && savedUrl.isNotEmpty;

    return {
      for (final field in apEditLocationFields)
        field.name: text[field.name]!.text.trim(),
      // Tells the backend to drop gallery pictures that are not listed here.
      'gallery_sync': '1',
      for (final (i, url) in savedGallery.indexed)
        'existing_gallery_images[$i]': url,
      for (final (i, name) in _removedImages.indexed) 'remove_images[$i]': name,
      if (hasLink) ...{
        if (videoUrl != savedUrl) 'video_url': videoUrl,
      } else if (!hasNewFile && (isFileRemoved || isLinkRemoved))
        'remove_video': '1',
    };
  }

  /// True when the property is saved.
  Future<bool> submit() async {
    if (isSubmitting.value) return false;
    closeKeyboard();

    if (quotaMessage.value.isNotEmpty) {
      AppToast.error(quotaMessage.value);
      return false;
    }

    final invalid = validate();
    if (invalid != null) {
      AppToast.error(errors[invalid]!.value);
      scrollToField(fieldKeys[invalid]);
      return false;
    }

    final video = videoFile.value;
    final images = {
      'main_image': mainImage.value,
      'floor_plan_image': floorPlanImage.value,
      'agent_image': agentImage.value,
    };

    uploadProgress(0);
    isSubmitting(true);
    final res = await _api.multipartPost(
      isEditing
          ? '/admin/properties/update/$propertyId'
          : '/admin/properties/add',
      fields: buildFields(),
      files: [
        for (final MapEntry(:key, :value) in images.entries)
          if (value != null) MultipartFileItem(keyName: key, file: value.file),
        for (final image in galleryImages)
          MultipartFileItem(keyName: 'gallery_images[]', file: image.file),
        if (!useVideoLink.value && video != null)
          MultipartFileItem(keyName: 'video', file: video),
      ],
      onProgress: (value) => uploadProgress(value),
    );
    isSubmitting(false);

    final data = res.data;
    if (!res.success || data is! Map || data['status'] != true) {
      AppToast.error(showServerErrors(data, errors));
      return false;
    }

    findController<MyPropertiesScreenController>()?.refreshProperties();
    findController<SellerDashboardController>()?.getDashboard();
    AppToast.success(
      data['message']?.toString() ??
          'Property ${isEditing ? 'updated' : 'created'} successfully.',
    );
    return true;
  }

  void clearForm() {
    for (final controller in text.values) {
      controller.clear();
    }
    category.value = null;
    subCategory.value = null;
    _cityRequest++;
    isCitiesLoading(false);
    _setDefaults();
    _clearCity();
    agentVerified(true);
    isFeatured(false);
    isLuxury(false);
    mainImage.value = null;
    galleryImages.clear();
    floorPlanImage.value = null;
    amenities.clear();
    customAmenity.clear();
    amenityError('');
    useVideoLink(false);
    videoFile.value = null;
    _syncRules();
  }

  @override
  void onClose() {
    for (final controller in text.values) {
      controller.dispose();
    }
    customAmenity.dispose();
    super.onClose();
  }
}
