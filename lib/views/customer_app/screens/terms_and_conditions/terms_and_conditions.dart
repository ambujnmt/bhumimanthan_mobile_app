import '../../../../utils/app_imports.dart';
import '../../../widgets/cms_page.dart';

class TermsAndConditions extends StatelessWidget {
  const TermsAndConditions({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsPage(
      title: 'Terms & Conditions',
      endPoint: '/settings/page/terms_conditions',
      contentOf: (data) => data['content']?.toString(),
    );
  }
}
