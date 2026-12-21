import 'package:bhumi_manthan/helpers/app_dialog.dart';
import 'package:bhumi_manthan/views/widgets/app_dropdown.dart';
import 'package:flutter/services.dart';

import '../../../../utils/app_imports.dart';
import '../../helpers/form_helper.dart';
import '../../widgets/form_widgets.dart';
import '../add_property_screen/widgets/ap_search_picker.dart';
import 'add_project_screen_controller.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _con = Get.put(AddProjectScreenController());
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
            title: _con.isEditing ? 'Edit Project' : 'Add Project',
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
          _imageSection(),
          formCard('Project Details', [
            _input('name', 'Project Name', 'Godrej Horizon', isRequired: true),
            _input('builder_name', 'Builder / Developer', 'Godrej Properties'),
            _input('configuration', 'Configuration', '2 & 3 BHK Apartments'),
            _launchStatusField(),
            _input(
              'description',
              'Description',
              'Short project description',
              isMultiline: true,
            ),
          ]),
          Obx(_locationSection),
          _priceSection(),
          formCard('Display on Website', [
            _input(
              'link',
              'Link (on click)',
              'https://builder-website.com',
              inputType: TextInputType.url,
            ),
            _input(
              'sort_order',
              'Display Order',
              '0',
              inputType: TextInputType.number,
              formatter: FilteringTextInputFormatter.digitsOnly,
              bottomPad: 6,
            ),
            formHelpText('Lower order number shows first on homepage.'),
            heightSpace10,
            Obx(() => formCheckbox('Show on website (Active)', _con.isActive)),
          ]),
        ],
      ),
    );
  }

  Widget _locationSection() {
    final state = _con.selected['state'] ?? '';
    final city = _con.selected['city'] ?? '';
    final locality = _con.selected['location'] ?? '';
    final isCitiesLoading = _con.isCitiesLoading.value;

    return formCard('Location', [
      _picker('state', 'State', state, 'Select State', () async {
        final value = await showApSearchPicker(
          title: 'Select State',
          items: _con.states.map((e) => e.name).toList(),
          selected: state,
        );
        if (value != null) _con.selectState(value);
      }),
      _picker(
        'city',
        'City',
        city,
        state.isEmpty
            ? 'Select state first'
            : isCitiesLoading
            ? 'Loading...'
            : 'Select City',
        () async {
          if (isCitiesLoading) return;
          if (_con.cities.isEmpty) {
            AppToast.info('Please select state first.');
            return;
          }
          final value = await showApSearchPicker(
            title: 'Select City',
            items: _con.cities.map((e) => e.name).toList(),
            selected: city,
          );
          if (value != null) _con.selectCity(value);
        },
      ),
      _picker(
        'location',
        'Locality / Sector',
        locality,
        city.isEmpty ? 'Select city first' : 'Search locality in $city',
        () async {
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
    ]);
  }

  Widget _picker(
    String name,
    String label,
    String value,
    String hint,
    VoidCallback onTap,
  ) {
    return KeyedSubtree(
      key: _con.fieldKeys[name],
      child: formPickerField(
        label: label,
        value: value,
        hint: hint,
        error: _con.errors[name],
        onTap: onTap,
      ),
    );
  }

  Widget _imageSection() {
    return formCard(
      'Project Image',
      subtitle:
          'JPG, PNG or WEBP. Images above $maxUploadImageKb KB are compressed '
          'automatically.',
      [
        KeyedSubtree(
          key: _con.fieldKeys['image'],
          child: Obx(
            () => formImageField(
              label: 'Project Image *',
              image: _con.image.value,
              savedUrl: _con.savedImage.value,
              width: 1600,
              height: 900,
              error: _con.errors['image']!.value,
              onPick: _con.pickImage,
              onClear: () => _con.image.value = null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _launchStatusField() {
    CustomDropdownItem toItem(String value) =>
        CustomDropdownItem(value: value, title: value);

    return Obx(() {
      final value = _con.launchStatus.value;
      const options = AddProjectScreenController.launchStatuses;
      return KeyedSubtree(
        key: _con.fieldKeys['launch_status'],
        child: AppDropdownField(
          label: 'Launch Status',
          hintText: 'Select Launch Status',
          errorText: _con.errors['launch_status'],
          selected: toItem(value),
          items: [
            // A saved value that is no longer offered can still be kept.
            if (!options.contains(value)) toItem(value),
            ...options.map(toItem),
          ],
          onSelect: (item) {
            closeKeyboard();
            if (item != null) _con.launchStatus(item.value as String);
          },
        ),
      );
    });
  }

  Widget _priceSection() {
    return formCard('Price', [
      _input(
        'starting_price',
        'Starting Price (₹)',
        '24500000',
        inputType: const TextInputType.numberWithOptions(decimal: true),
        formatter: FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        bottomPad: 6,
      ),
      ValueListenableBuilder(
        valueListenable: _con.text['starting_price']!,
        builder: (_, value, _) {
          final price = shortPrice(value.text);
          return price.isEmpty
              ? const SizedBox()
              : formHelpText('$price onwards');
        },
      ),
      heightSpace10,
      _input(
        'price_label',
        'Price Text (optional)',
        '₹2.45 Cr onwards',
        bottomPad: 6,
      ),
      formHelpText('Leave empty to show starting price.'),
    ]);
  }

  Widget _input(
    String name,
    String label,
    String hint, {
    bool isRequired = false,
    bool isMultiline = false,
    TextInputType? inputType,
    TextInputFormatter? formatter,
    double? bottomPad,
  }) {
    return KeyedSubtree(
      key: _con.fieldKeys[name],
      child: AppTextfield(
        label: label,
        hintText: hint,
        isRequired: isRequired,
        controller: _con.text[name],
        errorText: _con.errors[name],
        bottomPad: bottomPad,
        minLines: isMultiline ? 4 : null,
        maxLines: isMultiline ? 8 : 1,
        inputType: isMultiline ? TextInputType.multiline : inputType,
        inputAction: isMultiline ? TextInputAction.newline : null,
        capitalization: inputType == null
            ? TextCapitalization.sentences
            : TextCapitalization.none,
        inputFormatters: [?formatter],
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
                  text: _con.isEditing ? 'Save Changes' : 'Create Project',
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
