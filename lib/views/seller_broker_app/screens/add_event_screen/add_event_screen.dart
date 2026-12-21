import 'package:bhumi_manthan/helpers/app_dialog.dart';
import 'package:bhumi_manthan/views/widgets/app_dropdown.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../../../../utils/app_imports.dart';
import '../../widgets/form_widgets.dart';
import '../add_property_screen/widgets/ap_search_picker.dart';
import 'add_event_screen_controller.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _con = Get.put(AddEventScreenController());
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
            title: _con.isEditing ? 'Edit Event' : 'Add Event',
            scrollController: _scrollController,
          ),
          body: _con.isLoading.value
              ? AppLoader.widget()
              : !isReady
              ? ApiErrorWidget(
                  message: _con.loadError.value,
                  onRetry: _con.loadForm,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(_informationSection),
          Obx(_dateSection),
          Obx(_venueSection),
          Obx(_detailsSection),
          Obx(_showOnSection),
          Obx(_imagesSection),
          Obx(_brochureSection),
          Obx(_publishSection),
        ],
      ),
    );
  }

  Widget _informationSection() {
    const contactHelp =
        'Shared with visitors after they register for this event.';
    return formCard('Event Information', [
      _input(
        'title',
        'Event Title',
        'e.g. Mega Property Expo 2025',
        isRequired: true,
      ),
      _dropdown('event_type', 'Event Type', _con.types),
      _input(
        'organizer_name',
        'Organizer / Company Name',
        'Your Company Name',
        isRequired: true,
      ),
      _input(
        'brand_name',
        'Project / Brand Name (if applicable)',
        'e.g. Green Valley, Sky Towers',
      ),
      _input(
        'contact_phone',
        'Contact Phone Number',
        '10-digit mobile number',
        inputType: TextInputType.phone,
        formatter: TextInputFormatter.withFunction((_, next) {
          final phone = AddEventScreenController.cleanPhone(next.text);
          return phone == next.text
              ? next
              : TextEditingValue(
                  text: phone,
                  selection: TextSelection.collapsed(offset: phone.length),
                );
        }),
        helpText: contactHelp,
      ),
      _input(
        'contact_email',
        'Contact Email',
        'e.g. events@yourcompany.com',
        inputType: TextInputType.emailAddress,
        helpText: contactHelp,
      ),
      _input(
        'description',
        'Event Description',
        'Write about your event, key highlights, projects and offers',
        isRequired: true,
        isMultiline: true,
      ),
    ]);
  }

  Widget _dateSection() {
    return formCard('Date & Time', [
      for (final (first, second, label, isDate) in const [
        ('event_date', 'end_date', 'Date', true),
        ('start_time', 'end_time', 'Time', false),
      ])
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _dateTimeField(first, 'Start $label', isDate)),
            widthSpace12,
            Expanded(child: _dateTimeField(second, 'End $label', isDate)),
          ],
        ),
    ]);
  }

  Widget _dateTimeField(String name, String label, bool isDate) {
    final value = _con.selected[name] ?? '';
    final parsed = DateTime.tryParse(isDate ? value : '2000-01-01 $value');
    return _picker(
      name,
      label,
      value: value.isEmpty || parsed == null
          ? ''
          : DateFormat(isDate ? 'dd MMM yyyy' : 'hh:mm a').format(parsed),
      hint: 'Select',
      icon: isDate ? Icons.calendar_month_outlined : Icons.access_time,
      onTap: () => isDate
          ? _pickDate(name)
          : _pickTime(name, value.isEmpty ? null : parsed),
    );
  }

  Future<void> _pickDate(String name) async {
    final now = DateTime.now();
    final start = DateTime.tryParse(_con.selected['event_date'] ?? '');
    final current = DateTime.tryParse(_con.selected[name] ?? '') ?? now;
    final first = name == 'end_date' && start != null
        ? start
        : DateTime(now.year - 1);
    final date = await showDatePicker(
      context: context,
      initialDate: current.isBefore(first) ? first : current,
      firstDate: first,
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (date != null) {
      _con.select(name, DateFormat('yyyy-MM-dd').format(date));
    }
  }

  Future<void> _pickTime(String name, DateTime? current) async {
    final time = await showTimePicker(
      context: context,
      initialTime: current == null
          ? const TimeOfDay(hour: 10, minute: 0)
          : TimeOfDay.fromDateTime(current),
    );
    if (time == null) return;
    String pad(int value) => value.toString().padLeft(2, '0');
    _con.select(name, '${pad(time.hour)}:${pad(time.minute)}');
  }

  Widget _venueSection() {
    final state = _con.selected['state'] ?? '';
    final city = _con.selected['city'] ?? '';
    final isCitiesLoading = _con.isCitiesLoading.value;

    return formCard('Venue', [
      _input(
        'location',
        'Venue Name',
        'e.g. Taj Hotel, Convention Center',
        isRequired: true,
      ),
      _input(
        'address',
        'Full Address',
        'Address with landmarks, city, state, pincode',
        isRequired: true,
        isMultiline: true,
      ),
      _picker(
        'state',
        'State',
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
      _picker(
        'city',
        'City',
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
          if (value != null) _con.select('city', value);
        },
      ),
      _input(
        'map_url',
        'Google Map Location (optional)',
        'Paste Google Map Link',
        inputType: TextInputType.url,
        helpText: 'Map link or coordinates (e.g. 28.5355, 77.3910) both work.',
      ),
    ]);
  }

  Widget _detailsSection() {
    return formCard('Event Details', [
      _dropdown('expected_footfall', 'Expected Footfall', _con.footfalls),
      _input(
        'builders_attending',
        'Builders / Developers Attending',
        'e.g. DLF, Godrej, Tata Housing',
        isRequired: true,
        isMultiline: true,
      ),
      CustomText.kText('Key Highlights', size: 16),
      heightSpace10,
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final option in _con.highlightOptions)
            FilterChip(
              label: Text(option.label),
              selected: _con.highlights.contains(option.value),
              onSelected: (_) => _con.toggleHighlight(option.value),
              backgroundColor: white,
              selectedColor: AppColors.primary.withValues(alpha: .15),
              checkmarkColor: AppColors.primary,
            ),
        ],
      ),
      if (_con.highlights.contains('others')) ...[
        heightSpace10,
        _input(
          'highlight_other',
          'Other Highlight',
          'Please specify',
          isRequired: true,
        ),
      ],
    ]);
  }

  Widget _showOnSection() {
    final showOn = _con.showOn.value;
    return formCard('Show This Event On', [
      for (final (value, title, hint) in const [
        (
          'all',
          'Events page only',
          'Events page + home page, not on any property page.',
        ),
        (
          'property',
          'A specific property',
          "Events page + that property's detail page.",
        ),
        (
          'agent',
          'All my properties',
          'Events page + detail pages of all your properties.',
        ),
      ])
        InkWell(
          onTap: () => _con.showOn(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  showOn == value
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: showOn == value ? AppColors.primary : grey,
                ),
                widthSpace12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [CustomText.kText(title), formHelpText(hint)],
                  ),
                ),
              ],
            ),
          ),
        ),
      if (showOn == 'property') ...[
        heightSpace10,
        _dropdown('property_id', 'Property', _con.properties),
      ],
    ]);
  }

  Widget _imagesSection() {
    final images = _con.images;
    return formCard(
      'Event Images',
      subtitle:
          'JPG, PNG or WEBP, 1600 × 900 px, landscape. The first image is the '
          'banner.',
      [
        KeyedSubtree(
          key: _con.fieldKeys['images'],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomText.kText(
                'Event Banner / Images * (${images.length}/${_con.maxImages})',
                size: 16,
              ),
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
                  for (final image in images) _eventImage(image),
                  if (images.length < _con.maxImages)
                    formAddTile('Add Images', _con.pickImages),
                ],
              ),
              if (images.any(
                (e) =>
                    e.file != null &&
                    formImageNote(e.file!, 1600, 900).$2 != green,
              )) ...[
                heightSpace6,
                CustomText.kText(
                  'Some images are small or not 16:9, so they may blur or crop.',
                  size: 12,
                  color: red,
                ),
              ],
              formErrorText(_con.errors['images']!.value),
            ],
          ),
        ),
      ],
    );
  }

  Widget _eventImage(EventImage image) {
    final isBanner = identical(image, _con.images.first);
    final file = image.file;
    return Stack(
      fit: StackFit.expand,
      children: [
        formImagePreview(
          file == null
              ? AppNetworkImage(imgUrl: image.url, fit: BoxFit.cover)
              : formFileImage(file),
          onRemove: () => _con.images.remove(image),
        ),
        Positioned(
          left: 6,
          bottom: 6,
          child: InkWell(
            onTap: isBanner ? null : () => _con.setBanner(image),
            child: AppContainer(
              borderRadius: AppDimentions.boxRadiusXXS,
              color: isBanner ? AppColors.primary : white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: CustomText.kText(
                isBanner ? 'Banner' : 'Set Banner',
                size: 11,
                weight: FontWeight.bold,
                color: isBanner ? white : AppColors.secondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _brochureSection() {
    final file = _con.brochure.value;
    final savedUrl = _con.savedBrochure.value;
    return formCard(
      'Brochure / Invitation (optional)',
      subtitle: 'PDF, max ${AddEventScreenController.maxBrochureMb} MB.',
      [
        KeyedSubtree(
          key: _con.fieldKeys['brochure'],
          child: file == null && savedUrl.isEmpty
              ? SizedBox(
                  height: 100,
                  child: formAddTile('Upload PDF', _con.pickBrochure),
                )
              : Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_outlined, color: red),
                    widthSpace10,
                    Expanded(
                      child: InkWell(
                        onTap: file != null
                            ? null
                            : () => launchUrl(
                                Uri.parse(savedUrl),
                                mode: LaunchMode.externalApplication,
                              ),
                        child: CustomText.kText(
                          file != null
                              ? p.basename(file.path)
                              : 'View current brochure',
                          lines: 1,
                          color: file != null ? black : AppColors.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _con.removeBrochure,
                      icon: const Icon(Icons.close, color: grey),
                    ),
                  ],
                ),
        ),
        formErrorText(_con.errors['brochure']!.value),
      ],
    );
  }

  Widget _publishSection() {
    return formCard('Publish', [
      formHelpText(
        _con.isEditing
            ? 'Any change you save will send this event to admin for approval '
                  'again. It will be hidden from the website until it is '
                  'approved.'
            : 'Your event will be shown on the website after admin approval.',
      ),
      heightSpace10,
      formCheckbox('Show this event on the website (Active)', _con.isActive),
      KeyedSubtree(
        key: _con.fieldKeys['confirm'],
        child: formCheckbox(
          'I confirm that the information provided is accurate and I have the '
          'right to post this event. *',
          _con.isConfirmed,
        ),
      ),
      formErrorText(_con.errors['confirm']!.value),
    ]);
  }

  Widget _picker(
    String name,
    String label, {
    required String value,
    required String hint,
    required VoidCallback onTap,
    IconData icon = Icons.keyboard_arrow_down,
  }) {
    return KeyedSubtree(
      key: _con.fieldKeys[name],
      child: formPickerField(
        label: label,
        value: value,
        hint: hint,
        icon: icon,
        error: _con.errors[name],
        onTap: onTap,
      ),
    );
  }

  Widget _dropdown(String name, String label, List<EventOption> options) {
    CustomDropdownItem toItem(EventOption option) =>
        CustomDropdownItem(value: option.value, title: option.label);
    final value = _con.selected[name];
    final current = options.firstWhereOrNull((e) => e.value == value);

    return KeyedSubtree(
      key: _con.fieldKeys[name],
      child: AppDropdownField(
        label: label,
        hintText: 'Select $label',
        isRequired: true,
        errorText: _con.errors[name],
        selected: current == null ? null : toItem(current),
        items: options.map(toItem).toList(),
        onSelect: (item) {
          closeKeyboard();
          if (item != null) _con.select(name, item.value as String);
        },
      ),
    );
  }

  Widget _input(
    String name,
    String label,
    String hint, {
    bool isRequired = false,
    bool isMultiline = false,
    TextInputType? inputType,
    TextInputFormatter? formatter,
    String? helpText,
  }) {
    final field = AppTextfield(
      label: label,
      hintText: hint,
      isRequired: isRequired,
      controller: _con.text[name],
      errorText: _con.errors[name],
      bottomPad: helpText == null ? null : 6,
      minLines: isMultiline ? 3 : null,
      maxLines: isMultiline ? 8 : 1,
      inputType: isMultiline ? TextInputType.multiline : inputType,
      inputAction: isMultiline ? TextInputAction.newline : null,
      capitalization: inputType == null
          ? TextCapitalization.sentences
          : TextCapitalization.none,
      inputFormatters: [
        ?formatter,
        // Same limits as the website, which has none for the map link.
        if (name != 'map_url')
          LengthLimitingTextInputFormatter(isMultiline ? 1000 : 255),
      ],
    );
    return KeyedSubtree(
      key: _con.fieldKeys[name],
      child: helpText == null
          ? field
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [field, formHelpText(helpText), heightSpace15],
            ),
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
                  text: _con.isEditing ? 'Save Changes' : 'Submit Event',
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
}
