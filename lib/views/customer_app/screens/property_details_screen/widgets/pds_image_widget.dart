import 'package:dots_indicator/dots_indicator.dart';

import '../../../../../../utils/app_imports.dart';
import 'package:carousel_slider/carousel_slider.dart';

class PdsImageWidget extends StatefulWidget {
  const PdsImageWidget({super.key, this.images = const [''], this.onPlayVideo});
  final List<String> images;

  /// Shows a video button on the slider when set.
  final VoidCallback? onPlayVideo;

  @override
  State<PdsImageWidget> createState() => _PdsImageWidgetState();
}

class _PdsImageWidgetState extends State<PdsImageWidget> {
  final _currentIndex = 0.obs;

  final Set<String> _preloadedImages = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preloadBanners();
    });
  }

  Future<void> _preloadBanners() async {
    if (!mounted) return;

    final urls = widget.images
        .map((img) => img)
        .where((url) => url.isNotEmpty && !_preloadedImages.contains(url))
        .toSet();

    await Future.wait(
      urls.map((url) async {
        await AppNetworkImage.preload(url);
        if (mounted) {
          _preloadedImages.add(url);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    // if (images.isEmpty) {
    //   return AppNetworkImage(
    //     imgUrl: widget.con.data.value?.mainImage,
    //     height: Get.height * .4,
    //     width: Get.width,
    //     fit: BoxFit.cover,
    //   );
    // }
    return Stack(
      children: [
        CarouselSlider.builder(
          itemCount: images.length,
          options: CarouselOptions(
            viewportFraction: 1,
            height: Get.height * .4,
            autoPlay: images.length > 1,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 600),
            autoPlayCurve: Curves.easeInOut,
            enableInfiniteScroll: images.length > 1,
            onPageChanged: (index, reason) => _currentIndex(index),
          ),
          itemBuilder: (context, index, realIndex) {
            final imgUrl = images[index];
            return InkWell(
              onTap: () =>
                  Get.toNamed(AppRoutes.imageViewScreen, arguments: imgUrl),
              child: AppNetworkImage(
                imgUrl: imgUrl,
                // imgUrl:
                //     'https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?auto=format&fit=crop&w=900&q=80',
                fit: BoxFit.cover,
                width: Get.width,
              ),
            );
          },
        ),
        Positioned(
          bottom: AppDimentions.boxRadiusXL + 10,
          left: 0,
          right: 0,
          child: Obx(
            () => DotsIndicator(
              dotsCount: images.length,
              position: _currentIndex.value.toDouble(),
              decorator: DotsDecorator(
                color: AppColors.secondary,
                activeColor: AppColors.primary,
              ),
            ),
          ),
        ),
        if (widget.onPlayVideo != null)
          Positioned(
            right: AppDimentions.defaultScreenPadding,
            bottom: AppDimentions.boxRadiusXL + 8,
            child: Material(
              color: black.withValues(alpha: .6),
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onPlayVideo,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.play_circle_fill_rounded,
                        size: 24,
                        color: white,
                      ),
                      widthSpace6,
                      CustomText.kText(
                        'Video',
                        size: 13,
                        weight: FontWeight.w700,
                        color: white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
