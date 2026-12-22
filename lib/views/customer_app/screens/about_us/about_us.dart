import 'package:url_launcher/url_launcher.dart';

import '../../../../utils/app_imports.dart';

/// About Us page, managed in the admin panel and designed like the website's
/// about page. Used by the customer and the seller app.
class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  final _isLoading = true.obs;
  final _about = Rxn<Map>();

  /// Pictures of the page, set in the admin panel: hero, story_1, story_2,
  /// card_1 to card_3, features and contact.
  final _images = Rxn<Map>();

  /// Has the contact details, and the intro when the about page has none.
  final _footer = Rxn<Map>();

  static const _website = 'https://bhumimanthan.vercel.app';

  // Colours of the website.
  static const _navy = Color(0xff001737);
  static const _blue = Color(0xff283A86);
  static const _textDark = Color(0xff1A1F36);
  static const _textGrey = Color(0xff62748E);

  static const _featureIcons = {
    'shield': Icons.shield_outlined,
    'map': Icons.location_on_outlined,
    'compare': Icons.compare_outlined,
    'video': Icons.play_circle_outline,
    'calendar': Icons.calendar_today_outlined,
    'search': Icons.search,
    'home': Icons.home_outlined,
    'users': Icons.groups_outlined,
    'star': Icons.star_outline,
    'heart': Icons.favorite_border,
    'growth': Icons.trending_up,
  };

  static const _contactFields = [
    ('address', 'Address', Icons.location_on_outlined),
    ('phone', 'Phone', Icons.call_outlined),
    ('email', 'Email', Icons.email_outlined),
    ('hours', 'Office hours', Icons.access_time),
  ];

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
    final [aboutData, footerData] = await Future.wait([
      _fetch('/settings/about'),
      _fetch('/settings/footer'),
    ]);
    // A failed refresh keeps the content that is already shown.
    if (aboutData?['about'] case final Map about) {
      _about.value = about;
      final images = aboutData?['images'];
      _images.value = images is Map ? images : null;
    }
    if (footerData?['footer'] case final Map footer) _footer.value = footer;
  }

  /// The "data" object of a response. Null when the request fails.
  Future<Map?> _fetch(String endPoint) async {
    final res = await ApiServices().get(endPoint, skipLocation: true);
    final data = res.success && res.data is Map ? res.data['data'] : null;
    return data is Map ? data : null;
  }

  String _text(Map? data, String key) => data?[key]?.toString().trim() ?? '';

  /// Url of a picture of the page, empty when it is not set.
  String _image(String key) => _text(_images.value, key);

  List<Map> _list(Map data, String key) {
    final value = data[key];
    return value is List ? value.whereType<Map>().toList() : [];
  }

  /// Buttons of the page use website links. The ones that have a screen in the
  /// app open it, the others open the website.
  Future<void> _openLink(String href) async {
    final isSeller = UserController.isSeller();
    if (href == '/signUp' && isSeller) {
      Get.toNamed(SellerRoutes.addPropertyScreen);
      return;
    }
    if (href == '/web/property/searchProperties' && !isSeller) {
      Get.toNamed(AppRoutes.propertySearchScreen);
      return;
    }
    await _launch(href.startsWith('/') ? '$_website$href' : href);
  }

  Future<void> _launch(String url) async {
    try {
      if (await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (e) {
      debugPrint('Error opening $url: $e');
    }
    AppToast.error('Unable to open the link.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: CustomAppbar(title: 'About Us'),
      body: Obx(() {
        final about = _about.value;
        if (_isLoading.value) return AppLoader.widget();
        if (about == null) return ApiErrorWidget(onRetry: _load);
        return AppRefreshIndicator(
          onRefresh: _getData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _hero(about),
                _story(about),
                _cards(about),
                _features(about),
                _steps(about),
                _contact(about),
                SizedBox(height: MediaQuery.paddingOf(context).bottom),
              ],
            ),
          ),
        );
      }),
    );
  }

  // --------------------------------------------------------------- sections

  Widget _hero(Map about) {
    final aboutIntro = _text(about, 'intro');
    final intro = aboutIntro.isEmpty
        ? _text(_footer.value, 'about_text')
        : aboutIntro;
    final heroImage = _image('hero');
    final image = heroImage.isEmpty ? _text(about, 'image') : heroImage;
    return Stack(
      children: [
        // The picture hangs over the end of the dark area.
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 50,
          child: ColoredBox(color: _navy),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  text: '${_text(about, 'heading')} ',
                  children: [
                    TextSpan(
                      text: _text(about, 'heading_highlight'),
                      style: const TextStyle(color: Color(0xffF68B3C)),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: _headingStyle(32, white),
              ),
              if (intro.isNotEmpty) ...[
                heightSpace14,
                _body(
                  intro,
                  size: 15,
                  color: white.withValues(alpha: .8),
                  align: TextAlign.center,
                ),
              ],
              heightSpace22,
              Row(
                children: [
                  Expanded(
                    child: _button(
                      'Explore Properties',
                      () => _openLink('/web/property/searchProperties'),
                    ),
                  ),
                  widthSpace12,
                  Expanded(
                    child: _button(
                      'Contact Us',
                      () => Get.toNamed(AppRoutes.contactUs),
                      color: transparent,
                      border: Border.all(color: white.withValues(alpha: .4)),
                    ),
                  ),
                ],
              ),
              heightSpace28,
              if (image.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AppNetworkImage(imgUrl: image, fit: BoxFit.fitWidth),
                  ),
                )
              else
                // Keeps the dark area from ending at the buttons.
                const SizedBox(height: 50),
            ],
          ),
        ),
      ],
    );
  }

  Widget _story(Map about) {
    final title = _text(about, 'story_title');
    final paragraphs = _text(about, 'story_text')
        .split(RegExp(r'\n\s*\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (title.isEmpty && paragraphs.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_image('story_1').isNotEmpty) ...[
            Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 32, bottom: 32),
                  child: _picture('story_1', aspectRatio: 5 / 4),
                ),
                if (_image('story_2').isNotEmpty)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: FractionallySizedBox(
                        widthFactor: .5,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: _picture('story_2', aspectRatio: 5 / 4),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            heightSpace28,
          ],
          _heading(title),
          for (final (i, text) in paragraphs.indexed) ...[
            heightSpace14,
            _boldText(text, isLead: i == 0),
          ],
        ],
      ),
    );
  }

  Widget _cards(Map about) {
    final cards = _list(about, 'cards');
    if (cards.isEmpty) return const SizedBox();
    return _band(const Color(0xffFFF4EA), [
      _heading(_text(about, 'cards_title'), align: TextAlign.center),
      for (final (i, card) in cards.indexed) ...[
        heightSpace24,
        _card(card, _image('card_${i % 3 + 1}')),
      ],
    ]);
  }

  Widget _card(Map card, String image) {
    final text = _text(card, 'text');
    final points = card['points'];
    final linkLabel = _text(card, 'link_label');
    final linkHref = _text(card, 'link_href');
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: .12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (image.isNotEmpty)
            AppNetworkImage(imgUrl: image, height: 190, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_text(card, 'title'), style: _headingStyle(22, _navy)),
                if (text.isNotEmpty) ...[heightSpace8, _body(text)],
                if (points is List && points.isNotEmpty) ...[
                  heightSpace8,
                  for (final point in points)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check, size: 20, color: AppColors.primary),
                          widthSpace10,
                          Expanded(child: _body('$point', color: _textDark)),
                        ],
                      ),
                    ),
                ],
                if (linkLabel.isNotEmpty && linkHref.isNotEmpty) ...[
                  heightSpace22,
                  _button(linkLabel, () => _openLink(linkHref), color: _navy),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _features(Map about) {
    final features = _list(about, 'features');
    if (features.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 200),
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(24),
            decoration: _pictureBox('features'),
            child: Text(
              _text(about, 'features_title'),
              style: _headingStyle(30, white),
            ),
          ),
          heightSpace4,
          for (final feature in features)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary,
                    child: Icon(
                      _featureIcons[feature['icon']] ?? Icons.home_outlined,
                      size: 21,
                      color: white,
                    ),
                  ),
                  widthSpace16,
                  Expanded(child: _titleAndText(feature, 17, _textDark)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _steps(Map about) {
    final steps = _list(about, 'steps');
    if (steps.isEmpty) return const SizedBox();
    return _band(const Color(0xffEEF2FB), [
      _heading(_text(about, 'steps_title')),
      heightSpace28,
      for (final (i, step) in steps.indexed)
        Stack(
          children: [
            // Line to the next step.
            if (i < steps.length - 1)
              const Positioned(
                left: 27,
                top: 56,
                bottom: 0,
                width: 2,
                child: ColoredBox(color: Color(0xffC3CEEB)),
              ),
            Padding(
              padding: EdgeInsets.only(bottom: i < steps.length - 1 ? 24 : 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: _blue,
                    child: Text('${i + 1}', style: _headingStyle(20, white)),
                  ),
                  widthSpace20,
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: _titleAndText(step, 19, _navy),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    ]);
  }

  Widget _contact(Map about) {
    final text = _text(about, 'contact_text');
    final contact = _footer.value?['contact'];
    final rows = [
      if (contact is Map)
        for (final (key, label, icon) in _contactFields)
          if (_text(contact, key) case final value when value.isNotEmpty)
            _contactRow(label, value, icon, switch (key) {
              'phone' => () => makePhoneCall(value),
              'email' => () => _launch('mailto:$value'),
              _ => null,
            }),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: _pictureBox('contact', isDark: true),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _text(about, 'contact_title'),
              style: _headingStyle(31, white),
            ),
            if (text.isNotEmpty) ...[
              heightSpace10,
              _body(text, size: 16, color: white.withValues(alpha: .85)),
            ],
            heightSpace24,
            _button(
              'Send a Message',
              () => Get.toNamed(AppRoutes.contactUs),
              width: 180,
            ),
            if (rows.isNotEmpty) ...[
              heightSpace28,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(children: rows),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _contactRow(
    String label,
    String value,
    IconData icon,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            widthSpace16,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _body(label, size: 13),
                  heightSpace2,
                  CustomText.kText(
                    value,
                    lines: null,
                    weight: FontWeight.w600,
                    color: _textDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- pieces

  /// Full width coloured section.
  Widget _band(Color color, List<Widget> children) {
    return Container(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  TextStyle _headingStyle(double size, Color color) => CustomText.kTextStyle(
    size: size,
    weight: FontWeight.w800,
    family: CustomFonts.outfit,
    color: color,
  ).copyWith(height: 1.2);

  Widget _heading(String text, {TextAlign? align}) =>
      Text(text, textAlign: align, style: _headingStyle(28, _navy));

  Widget _body(
    String text, {
    double size = 14,
    Color color = _textGrey,
    TextAlign? align,
  }) => Text(
    text,
    textAlign: align,
    style: CustomText.kTextStyle(
      size: size,
      color: color,
    ).copyWith(height: 1.5),
  );

  Widget _titleAndText(Map data, double size, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText.kText(
          _text(data, 'title'),
          size: size,
          lines: null,
          weight: FontWeight.w700,
          color: color,
        ),
        heightSpace4,
        _body(_text(data, 'text')),
      ],
    );
  }

  /// The admin panel marks bold words as **word**.
  Widget _boldText(String text, {bool isLead = false}) {
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in text.split('**').indexed)
            TextSpan(
              text: part,
              style: i.isOdd
                  ? const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    )
                  : null,
            ),
        ],
      ),
      style: CustomText.kTextStyle(
        size: isLead ? 17 : 15,
        color: isLead ? const Color(0xff3B4663) : _textGrey,
      ).copyWith(height: 1.6),
    );
  }

  Widget _picture(String key, {required double aspectRatio}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: AppNetworkImage(imgUrl: _image(key), fit: BoxFit.cover),
      ),
    );
  }

  /// Picture background, darkened so that white text is readable on it. Plain
  /// dark blue when the picture is not set.
  BoxDecoration _pictureBox(String key, {bool isDark = false}) {
    final url = _image(key);
    return BoxDecoration(
      color: _navy,
      borderRadius: BorderRadius.circular(26),
      image: url.isEmpty
          ? null
          : DecorationImage(
              image: CachedNetworkImageProvider(url),
              fit: BoxFit.cover,
              onError: (e, _) => debugPrint('Error loading $url: $e'),
              colorFilter: ColorFilter.mode(
                _navy.withValues(alpha: isDark ? .8 : .4),
                BlendMode.srcATop,
              ),
            ),
    );
  }

  Widget _button(
    String text,
    VoidCallback onTap, {
    Color? color,
    BoxBorder? border,
    double? width,
  }) {
    return CustomButton(
      text: text,
      textSize: 14,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      width: width,
      color: color,
      border: border,
      onTap: onTap,
    );
  }
}
