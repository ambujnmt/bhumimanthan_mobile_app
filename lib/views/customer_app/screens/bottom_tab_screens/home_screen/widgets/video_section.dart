import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../../../helpers/orientation_helper.dart';
import '../../../../models/yt_video_model.dart';
import '../../../../../../utils/app_imports.dart';

class VideoSection extends StatelessWidget {
  final List<VideoModel> videos;
  const VideoSection({super.key, required this.videos});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = videos.where((v) => v.isActive).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      if (list.isEmpty) return const SizedBox.shrink();
      return list.isEmpty
          ? SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 20),
              child: SectionWidget(
                title: 'Watch What YouTubers Say About Us',
                content: SizedBox(
                  height: 280,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimentions.defaultScreenPadding,
                      vertical: 2,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => VideoCard(video: list[i]),
                  ),
                ),
              ),
            );
    });
  }
}

class VideoCard extends StatelessWidget {
  final VideoModel video;
  const VideoCard({super.key, required this.video});

  void _open(BuildContext context) {
    if (video.youtubeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video link valid nahi hai')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: video)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thumb = video.thumbnailUrl;

    return GestureDetector(
      onTap: () => _open(context),
      child: AppContainer(
        width: 280,
        clip: Clip.hardEdge,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(imgUrl: thumb, fit: BoxFit.cover),
                  // niche ka dark gradient taaki text padhne me aaye
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),

                  // play button
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        // border: Border.all(color: Colors.white),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppDimentions.screenPaddingS),
                child: CustomText.kText(
                  video.title,
                  weight: FontWeight.bold,
                  size: 17,
                  lines: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  final VideoModel video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with WidgetsBindingObserver {
  final widgetIns = WidgetsBinding.instance;

  late final YoutubePlayerController _controller;

  bool _isLandscape = false;

  @override
  void initState() {
    super.initState();
    widgetIns.addObserver(this);
    OrientationHelper.unlockRotation();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.video.youtubeId!,
      autoPlay: true,
      params: const YoutubePlayerParams(
        // showFullscreenButton: true,
        strictRelatedVideos: true,
        loop: true,
      ),
    );
  }

  /// Rotation hone pe chalta hai
  @override
  void didChangeMetrics() {
    final view = widgetIns.platformDispatcher.views.first;
    final size = view.physicalSize;
    final landscape = size.width > size.height;

    if (landscape == _isLandscape) return;
    _isLandscape = landscape;
    if (landscape) {
      OrientationHelper.hideStatusBar();
    } else {
      OrientationHelper.showStatusBar();
    }
  }

  @override
  void dispose() {
    widgetIns.removeObserver(this);
    _controller.close();
    OrientationHelper.showStatusBar();
    OrientationHelper.lockPortrait();
    super.dispose();
  }

  Future<void> _onBackPressed() async {
    if (_isLandscape) {
      OrientationHelper.lockPortrait();
      await waitForMilliSec(300);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) => _onBackPressed(),
      child: Scaffold(
        backgroundColor: black,
        appBar: CustomAppbar(title: widget.video.youtuberName),
        body: SafeArea(
          child: SizedBox.expand(
            child: YoutubePlayer(
              controller: _controller,
              aspectRatio: 16 / 9,
              backgroundColor: black,
            ),
          ),
        ),
      ),
    );
  }
}
