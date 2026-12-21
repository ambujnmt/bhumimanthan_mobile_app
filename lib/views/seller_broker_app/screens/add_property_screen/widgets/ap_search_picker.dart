import 'dart:async';

import '../../../../../utils/app_imports.dart';

/// Bottom sheet list with a search box.
///
/// [onSearch] adds online suggestions while typing, and [allowCustom] lets the
/// user pick the typed text itself.
Future<String?> showApSearchPicker({
  required String title,
  required List<String> items,
  String? selected,
  Future<List<String>> Function(String query)? onSearch,
  bool allowCustom = false,
}) {
  return showModalBottomSheet<String>(
    context: Get.context!,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (_) => _SearchPickerSheet(
      title: title,
      items: items,
      selected: selected,
      onSearch: onSearch,
      allowCustom: allowCustom,
    ),
  );
}

class _SearchPickerSheet extends StatefulWidget {
  final String title;
  final List<String> items;
  final String? selected;
  final Future<List<String>> Function(String query)? onSearch;
  final bool allowCustom;

  const _SearchPickerSheet({
    required this.title,
    required this.items,
    required this.selected,
    required this.onSearch,
    required this.allowCustom,
  });

  @override
  State<_SearchPickerSheet> createState() => _SearchPickerSheetState();
}

class _SearchPickerSheetState extends State<_SearchPickerSheet> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<String> _suggestions = [];
  bool _isSearching = false;

  String get _query => _searchController.text.trim();

  void _onChanged(String _) {
    _debounce?.cancel();
    final query = _query;
    final canSearch = widget.onSearch != null && query.length >= 2;

    setState(() {
      _suggestions = [];
      _isSearching = canSearch;
    });
    if (!canSearch) return;

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final result = await widget.onSearch!(query);
      // The text may have changed while waiting.
      if (!mounted || query != _query) return;
      setState(() {
        _suggestions = result;
        _isSearching = false;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final matches = widget.items
        .where((e) => e.toLowerCase().contains(query))
        .toList();
    final known = widget.items.map((e) => e.toLowerCase()).toSet();
    final suggestions = _suggestions
        .where((e) => !known.contains(e.toLowerCase()))
        .toList();
    final showCustom =
        widget.allowCustom &&
        query.isNotEmpty &&
        ![...matches, ...suggestions].any((e) => e.toLowerCase() == query);

    final rows = <Widget>[
      if (showCustom)
        _row(_query, label: 'Use "$_query"', icon: Icons.add_circle_outline),
      ...matches.map((e) => _row(e)),
      if (suggestions.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: CustomText.kText('Suggestions', size: 12, color: grey),
        ),
        ...suggestions.map((e) => _row(e, icon: Icons.location_on_outlined)),
      ],
      if (_isSearching) SizedBox(height: 70, child: AppLoader.widget(size: 28)),
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: Padding(
          padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
          child: Column(
            children: [
              CustomText.kText(widget.title, size: 18, weight: FontWeight.w600),
              heightSpace12,
              AppTextfield(
                controller: _searchController,
                hintText: 'Search...',
                bottomPad: 8,
                maxLines: 1,
                inputAction: TextInputAction.search,
                onChanged: _onChanged,
              ),
              Expanded(
                child: rows.isEmpty
                    ? Center(
                        child: CustomText.kText(
                          widget.onSearch != null && query.isEmpty
                              ? 'Type to search'
                              : 'No results found',
                          color: grey,
                        ),
                      )
                    : ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (_, i) => rows[i],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String value, {String? label, IconData? icon}) {
    final isSelected = value == widget.selected;
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimentions.defaultBoxRadius),
      onTap: () => Navigator.pop(context, value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: AppColors.primary),
              widthSpace8,
            ],
            Expanded(
              child: CustomText.kText(
                label ?? value,
                weight: isSelected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            if (isSelected)
              Icon(Icons.done, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
