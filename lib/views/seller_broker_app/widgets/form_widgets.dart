import 'package:bhumi_manthan/services/image_compress_service.dart';

import '../../../utils/app_imports.dart';

// Widgets shared by the add / edit forms of the seller app.

Widget formCard(String title, List<Widget> children, {String? subtitle}) {
  return AppContainer(
    margin: const EdgeInsets.only(bottom: 16),
    padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomText.kText(
          title,
          size: 17,
          weight: FontWeight.w700,
          family: CustomFonts.outfit,
          color: AppColors.secondary,
        ),
        if (subtitle != null) ...[heightSpace4, formHelpText(subtitle)],
        Divider(height: 24, color: grey.shade200),
        ...children,
      ],
    ),
  );
}

Widget formCheckbox(String title, RxBool value) {
  return InkWell(
    onTap: value.toggle,
    child: Row(
      children: [
        Checkbox(
          value: value.value,
          onChanged: (_) => value.toggle(),
          activeColor: AppColors.primary,
        ),
        Expanded(child: CustomText.kText(title)),
      ],
    ),
  );
}

/// One picture: the picked [image], else the already uploaded [savedUrl], else a
/// tile to pick one. Without [onRemoveSaved] the uploaded picture can only be
/// replaced.
Widget formImageField({
  required String label,
  required PreparedImage? image,
  required String? savedUrl,
  required int width,
  required int height,
  required VoidCallback onPick,
  required VoidCallback onClear,
  VoidCallback? onRemoveSaved,
  String error = '',
}) {
  final note = image == null ? null : formImageNote(image, width, height);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomText.kText(label, size: 16),
      heightSpace4,
      formHelpText(
        '$width × $height px, ${width == height ? 'square' : 'landscape'}.'
        '${savedUrl == null ? '' : ' Tap the image to replace it.'}',
      ),
      heightSpace10,
      SizedBox(
        height: 170,
        child: image != null
            ? formImagePreview(
                formFileImage(image),
                onTap: onPick,
                onRemove: onClear,
              )
            : savedUrl != null
            ? formImagePreview(
                AppNetworkImage(imgUrl: savedUrl, fit: BoxFit.cover),
                onTap: onPick,
                onRemove: onRemoveSaved,
              )
            : formAddTile('Select Image', onPick),
      ),
      if (note != null) ...[
        heightSpace6,
        CustomText.kText(note.$1, size: 12, color: note.$2),
      ],
      formErrorText(error),
    ],
  );
}

/// Same size check as the website.
(String, Color) formImageNote(PreparedImage image, int width, int height) {
  final ratio = width / height;
  final size = 'Selected: ${image.width} × ${image.height} px';
  if ((image.width / image.height - ratio).abs() / ratio > .2) {
    return ('$size · shape differs, may crop', red);
  }
  if (image.width < width * .6) return ('$size · small, may blur', red);
  return ('$size · looks good', green);
}

Widget formFileImage(PreparedImage image) =>
    Image.file(image.file, fit: BoxFit.cover, cacheWidth: 800);

Widget formImagePreview(
  Widget image, {
  VoidCallback? onTap,
  VoidCallback? onRemove,
}) {
  return Stack(
    fit: StackFit.expand,
    children: [
      GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
          child: image,
        ),
      ),
      if (onRemove != null)
        Positioned(
          top: 6,
          right: 6,
          child: InkWell(
            onTap: onRemove,
            child: const CircleAvatar(
              radius: 14,
              backgroundColor: Colors.black54,
              child: Icon(Icons.close, size: 16, color: white),
            ),
          ),
        ),
    ],
  );
}

Widget formAddTile(String label, VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppDimentions.boxRadiusXS),
    child: AppContainer(
      borderRadius: AppDimentions.boxRadiusXS,
      color: AppColors.primary.withValues(alpha: .05),
      borderColor: AppColors.primary.withValues(alpha: .5),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add_circle_outline, color: AppColors.primary),
          heightSpace4,
          CustomText.kText(label, size: 13, lines: 1, color: AppColors.primary),
        ],
      ),
    ),
  );
}

Widget formHelpText(String text) =>
    CustomText.kText(text, size: 12, lines: 4, color: AppColors.subtitle);

Widget formErrorText(String error) => error.isEmpty
    ? const SizedBox()
    : Padding(
        padding: const EdgeInsets.only(top: 6),
        child: CustomText.kText(error, size: 13, color: red),
      );

/// A read-only field that opens a picker.
Widget formPickerField({
  required String label,
  required String value,
  required String hint,
  required RxString? error,
  required VoidCallback onTap,
  IconData icon = Icons.keyboard_arrow_down,
}) {
  return AppTextfield(
    label: label,
    hintText: hint,
    isRequired: true,
    readOnly: true,
    textColor: black,
    maxLines: 1,
    controller: TextEditingController(text: value),
    errorText: error,
    actions: [Icon(icon, size: 26, color: grey[600])],
    onTap: () {
      closeKeyboard();
      onTap();
    },
  );
}
