import '../../../../utils/app_imports.dart';
import '../../../widgets/html_content.dart';

/// Questions and answers, managed in the admin panel. Used by the customer and
/// the seller app.
class Faqs extends StatefulWidget {
  const Faqs({super.key});

  @override
  State<Faqs> createState() => _FaqsState();
}

class _FaqsState extends State<Faqs> {
  final _isLoading = true.obs;

  /// Null until the questions are loaded.
  final _faqs = Rxn<List<Map>>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _isLoading(true);
    await _getData();
    _isLoading(false);
  }

  Future<void> _getData() async {
    final res = await ApiServices().get('/settings/faqs', skipLocation: true);
    final data = res.success && res.data is Map ? res.data['data'] : null;
    // A failed refresh keeps the questions that are already shown.
    if (data is! List) return;
    _faqs.value = data
        .whereType<Map>()
        .where((e) => e['status'] != 0 && e['status'] != false)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'FAQs'),
      body: Obx(() {
        final faqs = _faqs.value;
        if (_isLoading.value) return AppLoader.widget();
        if (faqs == null) return ApiErrorWidget(onRetry: _load);
        return AppRefreshIndicator(
          onRefresh: _getData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
            children: [
              if (faqs.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: CustomText.kText(
                    'No FAQs available.',
                    align: TextAlign.center,
                    color: grey,
                  ),
                ),
              for (final (i, faq) in faqs.indexed) _tile(faq, isOpen: i == 0),
            ],
          ),
        );
      }),
    );
  }

  Widget _tile(Map faq, {required bool isOpen}) {
    return AppContainer(
      margin: const EdgeInsets.only(bottom: 12),
      clip: Clip.antiAlias,
      child: Material(
        color: transparent,
        child: ExpansionTile(
          key: PageStorageKey('faq-${faq['id']}'),
          initiallyExpanded: isOpen,
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: AppColors.primary,
          collapsedIconColor: grey,
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          title: CustomText.kText(
            '${faq['question'] ?? ''}',
            lines: null,
            weight: FontWeight.w700,
            color: AppColors.secondary,
          ),
          children: [
            DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.subtitle,
              ),
              child: HtmlContent(data: '${faq['answer'] ?? ''}'),
            ),
          ],
        ),
      ),
    );
  }
}
