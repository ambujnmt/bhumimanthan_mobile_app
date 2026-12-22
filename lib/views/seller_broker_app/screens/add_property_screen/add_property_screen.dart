import 'package:bhumi_manthan/helpers/app_dialog.dart';
import 'package:bhumi_manthan/services/image_compress_service.dart';
import 'package:bhumi_manthan/views/seller_broker_app/helpers/form_helper.dart';
import 'package:bhumi_manthan/views/seller_broker_app/widgets/form_widgets.dart';
import 'package:bhumi_manthan/views/widgets/app_dropdown.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../../utils/app_imports.dart';
import 'add_property_screen_controller.dart';
import 'property_form_rules.dart';
import 'widgets/ap_search_picker.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _con = Get.put(AddPropertyScreenController());
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final isSaved = await _con.submit();
    // Get.back() would only close the open toast.
    if (isSaved && mounted) Navigator.of(context).pop();
  }

  Future<void> _clearForm() async {
    if (await AppDialog.confirm(message: 'Clear all the details?')) {
      _con.clearForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isReady = !_con.isLoading.value && _con.loadError.value.isEmpty;
      final isSubmitting = _con.isSubmitting.value;

      return PopScope(
        canPop: !isSubmitting,
        child: Scaffold(
          appBar: CustomAppbar(
            title: _con.isEditing ? 'Edit Property' : 'Add Property',
            scrollController: _scrollController,
          ),
          body: _con.isLoading.value
              ? AppLoader.widget()
              : !isReady
              ? ApiErrorWidget(
                  message: _con.loadError.value,
                  onRetry: _con.loadOptions,
                )
              : IgnorePointer(ignoring: isSubmitting, child: _form()),
          bottomNavigationBar: isReady ? _bottomBar(isSubmitting) : null,
        ),
      );
    });
  }

  // A plain scroll view keeps every field built, so that the first invalid
  // field can always be scrolled to.
  Widget _form() {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
      child: Obx(() {
        final rules = _con.rules.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_con.quotaMessage.value.isNotEmpty)
              _notice(_con.quotaMessage.value, title: 'Listing limit reached'),
            if (rules.kind != null)
              _notice(
                'Showing fields for ${rules.listingType} of this property '
                'type. Fields marked * are required.',
              ),
            for (final section in apSections) _section(section, rules),
            _homepageSection(),
            _imagesSection(),
            _amenitiesSection(),
            _videoSection(),
            _seoSection(),
          ],
        );
      }),
    );
  }

  Widget _bottomBar(bool isSubmitting) {
    return CustomBottomNavContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSubmitting) ...[
            Obx(
              () => LinearProgressIndicator(
                value: _con.uploadProgress.value,
                color: AppColors.primary,
                backgroundColor: AppColors.hint,
              ),
            ),
            heightSpace8,
          ],
          Row(
            children: [
              if (!_con.isEditing) ...[
                Expanded(
                  child: CustomButton(
                    text: 'Clear Form',
                    textSize: 15,
                    color: white,
                    textColor: AppColors.secondary,
                    border: Border.all(color: grey.shade300),
                    onTap: isSubmitting ? null : _clearForm,
                  ),
                ),
                widthSpace12,
              ],
              Expanded(
                flex: 2,
                child: CustomButton(
                  text: _con.isEditing ? 'Save Changes' : 'Create Property',
                  showLoader: _con.isSubmitting,
                  onTap: _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- sections

  Widget _section(ApSection section, PropertyFormRules rules) {
    return formCard(section.title, [
      if (section.title == apBasicSection) ..._categoryFields(),
      if (section.title == apLocationSection) ..._locationFields(),
      for (final field in section.fields)
        if (rules.isVisible(field.name)) _field(field, rules),
      if (_con.isEditing && section.title == apLocationSection)
        for (final field in apEditLocationFields) _field(field, rules),
      if (section.title == apAgentSection)
        formCheckbox('Agent is verified', _con.agentVerified),
      if (_con.isEditing && section.title == apAgentSection) ...[
        heightSpace10,
        _singleImage('agent_image', 'Agent Image', _con.agentImage, 400, 400),
      ],
    ]);
  }

  Widget _field(ApField field, PropertyFormRules rules) {
    final name = field.name;
    final label = rules.labelFor(field);
    final isRequired = rules.isRequired(field);

    if (field.type == ApFieldType.select) {
      final value = _con.selected[name] ?? '';
      final options = rules.optionsFor(field);
      return _keyed(
        name,
        _dropdown(
          name: name,
          label: label,
          isRequired: isRequired,
          selected: value.isEmpty
              ? null
              : CustomDropdownItem(value: value, title: value),
          items: [
            // Lets the user undo an optional choice.
            if (!isRequired) CustomDropdownItem(value: '', title: 'None'),
            // Saved values that are no longer offered can still be kept.
            if (value.isNotEmpty && !options.contains(value))
              CustomDropdownItem(value: value, title: value),
            for (final option in options)
              CustomDropdownItem(value: option, title: option),
          ],
          onSelect: (value) => _con.selectOption(name, value as String),
        ),
      );
    }

    final isMultiline = field.type == ApFieldType.multiline;
    final isDate = field.type == ApFieldType.date;
    return _keyed(
      name,
      AppTextfield(
        label: label,
        hintText: field.hint,
        isRequired: isRequired,
        controller: _con.text[name],
        errorText: _con.errors[name],
        readOnly: isDate,
        textColor: black,
        minLines: isMultiline ? 4 : null,
        maxLines: isMultiline ? 8 : 1,
        inputAction: isMultiline ? TextInputAction.newline : null,
        capitalization: TextCapitalization.sentences,
        inputType: switch (field.type) {
          ApFieldType.number => TextInputType.number,
          ApFieldType.amount => const TextInputType.numberWithOptions(
            decimal: true,
          ),
          ApFieldType.phone => TextInputType.phone,
          ApFieldType.multiline => TextInputType.multiline,
          _ => TextInputType.text,
        },
        inputFormatters: switch (field.type) {
          ApFieldType.number => [FilteringTextInputFormatter.digitsOnly],
          ApFieldType.amount => [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          ApFieldType.phone => [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
          ],
          _ => null,
        },
        actions: isDate
            ? [Icon(Icons.calendar_month_outlined, color: grey[600])]
            : null,
        onTap: isDate ? () => _pickDate(name) : null,
      ),
    );
  }

  List<Widget> _categoryFields() {
    final category = _con.category.value;
    final subCategory = _con.subCategory.value;

    CustomDropdownItem toItem(ApOption option) =>
        CustomDropdownItem(value: option.id, title: option.name);

    return [
      _keyed(
        'category_id',
        _dropdown(
          name: 'category_id',
          label: 'Category',
          isRequired: true,
          selected: category == null ? null : toItem(category),
          items: _con.categories.map(toItem).toList(),
          onSelect: (id) => _con.selectCategory(id as int),
        ),
      ),
      _keyed(
        'sub_category_id',
        category == null
            ? _pickerField(
                name: 'sub_category_id',
                label: 'Property Type',
                value: '',
                hint: 'Select category first',
                onTap: () => AppToast.info('Please select category first.'),
              )
            : _dropdown(
                name: 'sub_category_id',
                label: 'Property Type',
                isRequired: true,
                selected: subCategory == null ? null : toItem(subCategory),
                items: category.children.map(toItem).toList(),
                onSelect: (id) => _con.selectSubCategory(id as int),
              ),
      ),
    ];
  }

  List<Widget> _locationFields() {
    final state = _con.selected['state'] ?? '';
    final city = _con.selected['city'] ?? '';
    final locality = _con.selected['location'] ?? '';
    final isCitiesLoading = _con.isCitiesLoading.value;

    final (geoText, geoColor) = switch (_con.geoStatus.value) {
      GeoStatus.idle => ('', grey),
      GeoStatus.loading => ('Finding location...', grey),
      GeoStatus.found => ('✓ Location found', green),
      GeoStatus.error => (
        'Location not found. Check locality / city / state.',
        red,
      ),
    };

    return [
      _keyed(
        'state',
        _pickerField(
          name: 'state',
          label: 'State',
          value: state,
          hint: 'Select State',
          onTap: () async {
            final value = await showApSearchPicker(
              title: 'Select State',
              items: _con.states.map((e) => e.name).toList(),
              selected: state,
            );
            if (value != null) _con.selectState(value);
          },
        ),
      ),
      _keyed(
        'city',
        _pickerField(
          name: 'city',
          label: 'City',
          value: city,
          hint: state.isEmpty
              ? 'Select state first'
              : isCitiesLoading
              ? 'Loading...'
              : 'Select City',
          onTap: () async {
            if (state.isEmpty) {
              AppToast.info('Please select state first.');
              return;
            }
            if (isCitiesLoading) return;
            final value = await showApSearchPicker(
              title: 'Select City',
              items: _con.cities.map((e) => e.name).toList(),
              selected: city,
            );
            if (value != null) _con.selectCity(value);
          },
        ),
      ),
      _keyed(
        'location',
        _pickerField(
          name: 'location',
          label: 'Locality / Sector',
          value: locality,
          hint: city.isEmpty ? 'Select city first' : 'Search locality in $city',
          onTap: () async {
            if (city.isEmpty) {
              AppToast.info('Please select city first.');
              return;
            }
            final value = await showApSearchPicker(
              title: 'Locality in $city',
              items: _con.savedLocalities,
              selected: locality,
              onSearch: _con.searchLocalities,
              allowCustom: true,
            );
            if (value != null) _con.selectLocality(value);
          },
        ),
      ),
      Row(
        children: [
          Expanded(child: _coordinate('Latitude', _con.latitude.value)),
          widthSpace12,
          Expanded(child: _coordinate('Longitude', _con.longitude.value)),
        ],
      ),
      if (geoText.isNotEmpty) ...[
        CustomText.kText(geoText, size: 12, color: geoColor),
        heightSpace15,
      ],
      _keyed(
        'rera_number',
        AppTextfield(
          label: 'RERA Number (optional)',
          hintText: 'e.g. UPRERAPRJ12345',
          controller: _con.text['rera_number'],
          errorText: _con.errors['rera_number'],
          maxLines: 1,
          bottomPad: _con.isEditing ? null : 0,
          capitalization: TextCapitalization.characters,
          inputFormatters: [_transform(sanitizeRera)],
        ),
      ),
    ];
  }

  Widget _homepageSection() {
    return formCard(
      'Homepage Display',
      subtitle:
          'Show this property in homepage sections (website and mobile app, '
          'nearest first).',
      [
        formCheckbox('Featured Properties', _con.isFeatured),
        formCheckbox('Premium Luxury Listings', _con.isLuxury),
      ],
    );
  }

  Widget _imagesSection() {
    final gallery = _con.galleryImages;
    final count = _con.galleryCount;
    const minimum = AddPropertyScreenController.minGalleryImages;

    return formCard(
      'Property Images',
      subtitle:
          'JPG, PNG or WEBP. Images above '
          '$maxUploadImageKb KB are compressed '
          'automatically.',
      [
        _keyed(
          'main_image',
          _singleImage(
            'main_image',
            'Main Property Image *',
            _con.mainImage,
            1600,
            900,
            error: _con.errors['main_image']!.value,
          ),
        ),
        heightSpace20,
        _keyed(
          'gallery_images',
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomText.kText(
                'More Images * ($count/$minimum minimum)',
                size: 16,
              ),
              heightSpace4,
              formHelpText('1600 × 900 px, landscape.'),
              heightSpace10,
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 16 / 10,
                children: [
                  for (final url in _con.savedGallery)
                    formImagePreview(
                      AppNetworkImage(imgUrl: url, fit: BoxFit.cover),
                      onRemove: () => _con.savedGallery.remove(url),
                    ),
                  for (final image in gallery)
                    formImagePreview(
                      formFileImage(image),
                      onRemove: () => gallery.remove(image),
                    ),
                  formAddTile('Add Images', _con.pickGalleryImages),
                  // Empty places show how many images are still needed.
                  for (var i = count + 2; i <= minimum; i++)
                    formAddTile('Image $i', _con.pickGalleryImages),
                ],
              ),
              if (gallery.any(
                (e) => formImageNote(e, 1600, 900).$2 != green,
              )) ...[
                heightSpace6,
                CustomText.kText(
                  'Some images are small or not 16:9, so they may blur or crop.',
                  size: 12,
                  color: red,
                ),
              ],
              formErrorText(_con.errors['gallery_images']!.value),
            ],
          ),
        ),
        heightSpace20,
        _singleImage(
          'floor_plan_image',
          'Floor Plan Image',
          _con.floorPlanImage,
          1200,
          900,
        ),
        for (final (name, label) in const [
          ('image_2', 'Image 2'),
          ('image_3', 'Image 3'),
        ])
          if (_con.savedImages[name] case final url?) ...[
            heightSpace20,
            CustomText.kText(label, size: 16),
            heightSpace10,
            SizedBox(
              height: 170,
              child: formImagePreview(
                AppNetworkImage(imgUrl: url, fit: BoxFit.cover),
                onRemove: () => _con.removeSavedImage(name),
              ),
            ),
          ],
      ],
    );
  }

  Widget _amenitiesSection() {
    final count = _con.amenities.length;
    final custom = _con.customAmenities;

    return formCard(
      'Amenities',
      subtitle:
          'Tick what this property has. Shown on the property page. Optional.'
          '${count > 0 ? ' ($count selected)' : ''}',
      [
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            mainAxisSpacing: 7,
            crossAxisSpacing: 7,
            maxCrossAxisExtent: 150,
            childAspectRatio: 2.2,
          ),
          children: [
            for (final name in AddPropertyScreenController.amenityOptions)
              _amenityTile(name, isSelected: _con.hasAmenity(name)),
            // Added amenities are always selected; tapping removes them.
            for (final name in custom)
              _amenityTile(name, isSelected: true, isCustom: true),
          ],
        ),
        heightSpace15,
        AppTextfield(
          label: 'Add other amenity',
          hintText: 'e.g. Sea View',
          controller: _con.customAmenity,
          maxLines: 1,
          bottomPad: 0,
          capitalization: TextCapitalization.words,
          inputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              AddPropertyScreenController.maxAmenityLength,
            ),
          ],
          onChanged: (_) => _con.amenityError(''),
        ),
        heightSpace15,
        CustomButton(
          height: 48,
          text: 'Add',
          textSize: 14,
          onTap: () {
            closeKeyboard();
            _con.addCustomAmenity();
          },
        ),
        formErrorText(_con.amenityError.value),
      ],
    );
  }

  Widget _amenityTile(
    String name, {
    required bool isSelected,
    bool isCustom = false,
  }) {
    return Material(
      color: isSelected ? AppColors.primary.withValues(alpha: .1) : white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: isSelected ? AppColors.primary : grey.shade300),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _con.toggleAmenity(name),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Icon(
                isCustom
                    ? Icons.close
                    : isSelected
                    ? Icons.check_box
                    : Icons.check_box_outline_blank,
                size: 18,
                color: isCustom
                    ? red
                    : isSelected
                    ? AppColors.primary
                    : grey.shade400,
              ),
              widthSpace4,
              Expanded(
                child: CustomText.kText(
                  name,
                  size: 12,
                  lines: 2,
                  color: isSelected ? AppColors.secondary : AppColors.subtitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _videoSection() {
    final isLink = _con.useVideoLink.value;
    final file = _con.videoFile.value;
    final hasSavedFile = _con.hasSavedVideoFile.value;
    final staysUntilSaved = isLink
        ? hasSavedFile
        : _con.hasSavedVideoUrl.value && file == null;

    return formCard(
      'Upload Videos',
      subtitle:
          'Optional. Add one video: upload a file or paste a link, not both.',
      [
        Row(
          children: [
            for (final (title, value) in const [
              ('Upload Video', false),
              ('Video Link', true),
            ]) ...[
              Expanded(
                child: CustomButton(
                  height: 42,
                  text: title,
                  textSize: 14,
                  color: isLink == value ? AppColors.primary : white,
                  textColor: isLink == value ? white : AppColors.subtitle,
                  border: Border.all(color: grey.shade300),
                  onTap: () => _con.useVideoLink(value),
                ),
              ),
              if (!value) widthSpace10,
            ],
          ],
        ),
        heightSpace15,
        if (staysUntilSaved) ...[
          formHelpText(
            'Your saved ${isLink ? 'video' : 'link'} stays until you add a new '
            '${isLink ? 'link' : 'video'} here and save.',
          ),
          heightSpace10,
        ],
        if (!isLink && file == null && hasSavedFile)
          _videoRow(
            'Saved video',
            onRemove: () => _con.hasSavedVideoFile(false),
          ),
        if (isLink)
          _keyed(
            'video_url',
            AppTextfield(
              label: 'Video Link',
              hintText: 'https://www.youtube.com/watch?v=...',
              controller: _con.text['video_url'],
              errorText: _con.errors['video_url'],
              inputType: TextInputType.url,
              maxLines: 1,
              bottomPad: 0,
            ),
          )
        else if (file == null)
          SizedBox(
            height: 85,
            child: formAddTile(
              hasSavedFile ? 'Replace Video' : 'Select Video',
              _con.pickVideo,
            ),
          )
        else
          _videoRow(
            p.basename(file.path),
            onRemove: () => _con.videoFile.value = null,
          ),
        if (!isLink) ...[
          heightSpace6,
          formHelpText(
            'MP4, WEBM or MOV, max '
            '${AddPropertyScreenController.maxVideoMb} MB.',
          ),
        ],
      ],
    );
  }

  Widget _videoRow(String title, {required VoidCallback onRemove}) {
    return Row(
      children: [
        Icon(Icons.videocam_outlined, color: AppColors.primary),
        widthSpace8,
        Expanded(child: CustomText.kText(title, size: 14)),
        IconButton(
          tooltip: 'Remove video',
          onPressed: onRemove,
          icon: const Icon(Icons.close, color: red),
        ),
      ],
    );
  }

  Widget _seoSection() {
    final text = _con.text;

    Widget input(
      String name,
      String label,
      String hint, {
      int? limit,
      int max = 255,
      int lines = 1,
      TextInputFormatter? formatter,
    }) {
      return ValueListenableBuilder(
        valueListenable: text[name]!,
        builder: (_, value, _) => AppTextfield(
          label: limit == null ? label : '$label (${value.text.length}/$limit)',
          hintText: hint,
          controller: text[name],
          minLines: lines,
          maxLines: lines,
          inputFormatters: [?formatter, LengthLimitingTextInputFormatter(max)],
        ),
      );
    }

    return formCard(
      'SEO Settings',
      subtitle:
          'Optional. Controls how this page appears on Google. Empty fields '
          'are filled automatically.',
      [
        input(
          'slug',
          'URL Slug',
          'page-url',
          formatter: _transform(
            (value) => value
                .toLowerCase()
                .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                .replaceAll(RegExp(r'^-+'), ''),
          ),
        ),
        if (_con.isEditing) ...[
          formHelpText('Old links stop working if you change the URL slug.'),
          heightSpace15,
        ],
        input(
          'meta_title',
          'Meta Title',
          '3 BHK Luxury Apartment for Sale in Gurugram',
          limit: 60,
        ),
        input(
          'meta_description',
          'Meta Description',
          'Short summary shown in search results',
          limit: 160,
          max: 500,
          lines: 3,
        ),
        input(
          'meta_keywords',
          'Meta Keywords',
          '3 bhk flat, apartment in gurugram',
          max: 500,
        ),
        CustomText.kText('Search Preview', size: 16),
        heightSpace7,
        _searchPreview(),
      ],
    );
  }

  Widget _searchPreview() {
    final text = _con.text;
    final place = [
      _con.selected['location'] ?? '',
      _con.selected['city'] ?? '',
    ].where((e) => e.isNotEmpty).join(', ');

    return ListenableBuilder(
      listenable: Listenable.merge([
        text['slug'],
        text['title'],
        text['description'],
        text['meta_title'],
        text['meta_description'],
      ]),
      builder: (_, _) {
        String value(String name) => text[name]!.text.trim();
        String firstOf(List<String> options) =>
            options.firstWhere((e) => e.isNotEmpty, orElse: () => '');

        final heading = [
          value('title'),
          place,
        ].where((e) => e.isNotEmpty).join(' in ');
        final slug = firstOf([
          slugify(value('slug')),
          slugify(value('title')),
          'page-url',
        ]);

        return AppContainer(
          borderColor: grey.shade300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              formHelpText('/web/propertyDetail/$slug'),
              heightSpace4,
              CustomText.kText(
                firstOf([
                  value('meta_title'),
                  if (heading.isNotEmpty) '$heading | Bhumi Manthan',
                  'Bhumi Manthan',
                ]),
                size: 17,
                color: fromHex('1a0dab'),
              ),
              heightSpace4,
              CustomText.kText(
                firstOf([
                  value('meta_description'),
                  value('description'),
                  heading,
                  'Add a description to see it here.',
                ]),
                size: 13,
                lines: 3,
                weight: FontWeight.w400,
                color: AppColors.subtitle,
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------- helpers

  Widget _keyed(String name, Widget child) =>
      KeyedSubtree(key: _con.fieldKeys[name], child: child);

  Widget _dropdown({
    required String name,
    required String label,
    required bool isRequired,
    required CustomDropdownItem? selected,
    required List<CustomDropdownItem> items,
    required void Function(dynamic value) onSelect,
  }) {
    return AppDropdownField(
      label: label,
      hintText: 'Select $label',
      isRequired: isRequired,
      errorText: _con.errors[name],
      selected: selected,
      items: items,
      onSelect: (item) {
        closeKeyboard();
        if (item != null) onSelect(item.value);
      },
    );
  }

  Widget _pickerField({
    required String name,
    required String label,
    required String value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return formPickerField(
      label: label,
      value: value,
      hint: hint,
      error: _con.errors[name],
      onTap: onTap,
    );
  }

  Widget _coordinate(String label, String value) {
    return AppTextfield(
      label: label,
      hintText: 'Auto',
      readOnly: true,
      maxLines: 1,
      controller: TextEditingController(text: value),
    );
  }

  Future<void> _pickDate(String name) async {
    closeKeyboard();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_con.text[name]!.text) ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (date == null) return;
    _con.text[name]!.text = DateFormat('yyyy-MM-dd').format(date);
    _con.errors[name]!('');
  }

  TextInputFormatter _transform(String Function(String value) clean) {
    return TextInputFormatter.withFunction((_, next) {
      final cleaned = clean(next.text);
      if (cleaned == next.text) return next;
      // Keeps the cursor in place when only the letter case changed.
      final offset = cleaned.length == next.text.length
          ? next.selection.end
          : cleaned.length;
      return TextEditingValue(
        text: cleaned,
        selection: TextSelection.collapsed(offset: offset),
      );
    });
  }

  Widget _singleImage(
    String name,
    String label,
    Rxn<PreparedImage> target,
    int width,
    int height, {
    String error = '',
  }) {
    return formImageField(
      label: label,
      image: target.value,
      savedUrl: _con.savedImages[name],
      width: width,
      height: height,
      error: error,
      onPick: () => _con.pickImage(target),
      onClear: () => target.value = null,
      // The main image is required, so it can only be replaced.
      onRemoveSaved: name == 'main_image'
          ? null
          : () => _con.removeSavedImage(name),
    );
  }

  Widget _notice(String message, {String? title}) {
    return AppContainer(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppColors.primary.withValues(alpha: .08),
      borderColor: AppColors.primary.withValues(alpha: .3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) CustomText.kText(title, weight: FontWeight.w700),
          CustomText.kText(
            message,
            size: 13,
            lines: null,
            color: AppColors.secondary,
          ),
        ],
      ),
    );
  }
}
