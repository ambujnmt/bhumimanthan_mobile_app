import 'package:bhumi_manthan/views/customer_app/models/blog_model.dart';

import '../../../../utils/app_imports.dart';
import 'widgets/abs_list_card_widget.dart';

class AllBlogsScreen extends StatefulWidget {
  const AllBlogsScreen({super.key});

  @override
  State<AllBlogsScreen> createState() => _AllBlogsScreenState();
}

class _AllBlogsScreenState extends State<AllBlogsScreen> {
  final _api = ApiServices();

  final sc = ScrollController();

  final isLoading = true.obs;

  final items = <BlogModel>[].obs;

  Future<void> _getData() async {
    final res = await _api.get('/blogs');
    if (!res.success) return;
    items.value = JsonParser.parseList<BlogModel>(
      res.data['data']['blogs'],
      (json) => BlogModel.fromJson(json),
    );
  }

  Future<void> refreshData() async {
    isLoading(true);
    await _getData();
    isLoading(false);
  }

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(scrollController: sc, title: 'News & Insights'),
      body: Obx(
        () => AppRefreshIndicator(
          onRefresh: refreshData,
          child: isLoading.value
              ? AppLoader.widget()
              : ListView.separated(
                  controller: sc,
                  padding: EdgeInsets.fromLTRB(
                    AppDimentions.defaultScreenPadding,
                    AppDimentions.defaultScreenPadding,
                    AppDimentions.defaultScreenPadding,
                    100,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) =>
                      blogListCard(blog: items[index]),
                  separatorBuilder: (context, index) => heightSpace10,
                ),
        ),
      ),
    );
  }
}
