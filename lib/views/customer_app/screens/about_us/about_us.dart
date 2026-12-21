import '../../../../utils/app_imports.dart';
import '../../../widgets/cms_page.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({super.key});

  // The backend has no About Us page. Its about text and contact details are
  // part of the website footer settings.
  String? _contentOf(Map data) {
    final footer = data['footer'];
    if (footer is! Map) return null;

    String textOf(dynamic value) =>
        htmlEscape.convert(value?.toString().trim() ?? '');

    final about = textOf(footer['about_text']);
    final contact = footer['contact'];
    final details = [
      if (contact is Map)
        for (final (key, label) in const [
          ('address', 'Address'),
          ('phone', 'Phone'),
          ('email', 'Email'),
          ('hours', 'Working Hours'),
        ])
          if (textOf(contact[key]) case final value when value.isNotEmpty)
            '<p><strong>$label:</strong> $value</p>',
    ];
    return [
      if (about.isNotEmpty) '<p>$about</p>',
      if (details.isNotEmpty) '<h2>Contact Us</h2>',
      ...details,
    ].join();
  }

  @override
  Widget build(BuildContext context) {
    return CmsPage(
      title: 'About Us',
      endPoint: '/settings/footer',
      contentOf: _contentOf,
    );
  }
}
