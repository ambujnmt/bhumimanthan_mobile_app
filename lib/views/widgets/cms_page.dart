import '../../utils/app_imports.dart';
import 'html_content.dart';

/// Screen with HTML content that is managed in the admin panel.
class CmsPage extends StatefulWidget {
  final String title;
  final String endPoint;

  /// Reads the HTML from the "data" object of the response.
  final String? Function(Map data) contentOf;

  const CmsPage({
    super.key,
    required this.title,
    required this.endPoint,
    required this.contentOf,
  });

  @override
  State<CmsPage> createState() => _CmsPageState();
}

class _CmsPageState extends State<CmsPage> {
  final isLoading = true.obs;
  final content = ''.obs;

  Future<void> _getData() async {
    final res = await ApiServices().get(widget.endPoint, skipLocation: true);
    final data = res.success && res.data is Map ? res.data['data'] : null;
    // A failed refresh keeps the content that is already shown.
    if (data is Map) content.value = widget.contentOf(data) ?? '';
  }

  Future<void> _load() async {
    isLoading(true);
    await _getData();
    isLoading(false);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: widget.title),
      body: Obx(
        () => isLoading.value
            ? AppLoader.widget()
            : content.value.isEmpty
            ? ApiErrorWidget(onRetry: _load)
            : AppRefreshIndicator(
                onRefresh: _getData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
                  child: SizedBox(
                    width: double.infinity,
                    child: HtmlContent(data: content.value),
                  ),
                ),
              ),
      ),
    );
  }
}
