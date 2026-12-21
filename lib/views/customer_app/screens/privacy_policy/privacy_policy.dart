import '../../../../utils/app_imports.dart';
import '../../../widgets/cms_page.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsPage(
      title: 'Privacy Policy',
      endPoint: '/settings/page/privacy_policy',
      contentOf: (data) => data['content']?.toString(),
    );
  }
}
