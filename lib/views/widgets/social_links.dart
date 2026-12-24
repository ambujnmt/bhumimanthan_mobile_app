import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/app_imports.dart';

/// Social media icons, with the links set for the website footer in the admin
/// panel. Platforms without a link are grey. Shows nothing until loaded.
class SocialLinks extends StatefulWidget {
  const SocialLinks({super.key});

  @override
  State<SocialLinks> createState() => _SocialLinksState();
}

class _SocialLinksState extends State<SocialLinks> {
  static const _platforms = [
    ('facebook', 'Facebook', FontAwesomeIcons.facebookF, Color(0xFF1877F2)),
    ('instagram', 'Instagram', FontAwesomeIcons.instagram, Color(0xFFE4405F)),
    ('twitter', 'X (Twitter)', FontAwesomeIcons.xTwitter, Colors.black),
    ('linkedin', 'LinkedIn', FontAwesomeIcons.linkedinIn, Color(0xFF0A66C2)),
    ('youtube', 'YouTube', FontAwesomeIcons.youtube, Color(0xFFFF0000)),
  ];

  /// Link of every platform, null when it has none. Empty until loaded. Static,
  /// so it is loaded only once and not again when the widget is rebuilt after
  /// being scrolled out of view, or shown in another menu.
  static final _links = <String, Uri?>{}.obs;
  static bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_links.isNotEmpty || _isLoading) return;
    _isLoading = true;
    try {
      await _fetch();
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _fetch() async {
    final res = await ApiServices().get('/settings/footer', skipLocation: true);
    final data = res.success && res.data is Map ? res.data['data'] : null;
    final footer = data is Map ? data['footer'] : null;
    final social = footer is Map ? footer['social'] : null;
    if (social is! Map) return;
    _links.assignAll({
      for (final (key, _, _, _) in _platforms)
        key: _toUri('${social[key] ?? ''}'.trim()),
    });
  }

  /// Null when the admin saved nothing, or some other text instead of a link.
  Uri? _toUri(String link) {
    if (link.contains(' ') || !link.contains('.')) return null;
    final uri = Uri.tryParse(
      link.startsWith(RegExp('https?://')) ? link : 'https://$link',
    );
    return uri == null || uri.host.isEmpty ? null : uri;
  }

  Future<void> _open(String name, Uri? uri) async {
    if (uri == null) {
      AppToast.info('$name link is not available yet.');
      return;
    }
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (e) {
      debugPrint('Error opening $uri: $e');
    }
    AppToast.error('Unable to open $name.');
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_links.isEmpty) return const SizedBox();
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          children: [
            CustomText.kText(
              'FOLLOW US',
              size: 12,
              weight: FontWeight.w700,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              children: [
                for (final (key, name, icon, color) in _platforms)
                  _button(name, icon, color, _links[key]),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _button(String name, FaIconData icon, Color brandColor, Uri? uri) {
    final color = uri == null ? Colors.grey.shade400 : brandColor;
    return IconButton(
      tooltip: name,
      onPressed: () => _open(name, uri),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(46),
        backgroundColor: color.withValues(alpha: uri == null ? .15 : .08),
      ),
      icon: FaIcon(icon, size: 20, color: color),
    );
  }
}
