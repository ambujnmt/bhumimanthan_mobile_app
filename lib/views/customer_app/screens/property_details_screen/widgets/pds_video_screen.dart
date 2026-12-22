import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../../helpers/orientation_helper.dart';
import '../../../../../utils/app_imports.dart';
import '../../../models/propertiy_details_model.dart';

/// Opens the video of a property. When it has both an uploaded video and a
/// video link, asks which one to play.
Future<void> openPropertyVideo(PropertyDetailsModel property) async {
  final options = [
    if (property.videoFile.isNotEmpty)
      ('Property Video', Icons.play_circle_outline, false),
    if (property.videoUrl.isNotEmpty)
      (
        property.youtubeId == null ? 'Video Link' : 'YouTube Video',
        Icons.smart_display_outlined,
        true,
      ),
  ];
  if (options.isEmpty) return;

  var isLink = options.first.$3;
  if (options.length > 1) {
    final picked = await Get.bottomSheet<bool>(
      SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            heightSpace10,
            CustomText.kText('Watch Video', size: 17, weight: FontWeight.w700),
            heightSpace6,
            for (final (label, icon, value) in options)
              ListTile(
                leading: Icon(icon, color: AppColors.primary),
                title: Text(label),
                onTap: () => Get.back(result: value),
              ),
            heightSpace10,
          ],
        ),
      ),
      backgroundColor: white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
    if (picked == null) return;
    isLink = picked;
  }

  if (!isLink) {
    Get.to(
      () => PdsVideoScreen(title: property.title, fileUrl: property.videoFile),
    );
    return;
  }
  final youtubeId = property.youtubeId;
  if (youtubeId != null) {
    Get.to(() => PdsVideoScreen(title: property.title, youtubeId: youtubeId));
    return;
  }
  // Not YouTube: let the phone open the link.
  try {
    if (await launchUrl(
      Uri.parse(property.videoUrl),
      mode: LaunchMode.externalApplication,
    )) {
      return;
    }
  } catch (e) {
    debugPrint('Error opening ${property.videoUrl}: $e');
  }
  AppToast.error('Unable to open the video.');
}

/// Plays a YouTube video ([youtubeId]) or an uploaded video file ([fileUrl]).
/// Can be turned to landscape.
class PdsVideoScreen extends StatefulWidget {
  final String title;
  final String? youtubeId;
  final String? fileUrl;

  const PdsVideoScreen({
    super.key,
    required this.title,
    this.youtubeId,
    this.fileUrl,
  });

  @override
  State<PdsVideoScreen> createState() => _PdsVideoScreenState();
}

class _PdsVideoScreenState extends State<PdsVideoScreen>
    with WidgetsBindingObserver {
  final _binding = WidgetsBinding.instance;

  YoutubePlayerController? _youtube;
  VideoPlayerController? _file;
  bool _hasError = false;
  bool _isLandscape = false;

  @override
  void initState() {
    super.initState();
    _binding.addObserver(this);
    OrientationHelper.unlockRotation();
    if (widget.youtubeId != null) {
      _youtube = YoutubePlayerController.fromVideoId(
        videoId: widget.youtubeId!,
        autoPlay: true,
        params: const YoutubePlayerParams(strictRelatedVideos: true),
      );
    } else {
      _initFile();
    }
  }

  Future<void> _initFile() async {
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.fileUrl ?? ''),
    );
    _file = controller;
    try {
      await controller.initialize();
      await controller.play();
    } catch (e) {
      debugPrint('Error playing ${widget.fileUrl}: $e');
      _hasError = true;
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeMetrics() {
    final size = _binding.platformDispatcher.views.first.physicalSize;
    final landscape = size.width > size.height;
    if (landscape == _isLandscape) return;
    _isLandscape = landscape;
    landscape
        ? OrientationHelper.hideStatusBar()
        : OrientationHelper.showStatusBar();
  }

  @override
  void dispose() {
    _binding.removeObserver(this);
    _youtube?.close();
    _file?.dispose();
    OrientationHelper.showStatusBar();
    OrientationHelper.lockPortrait();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: black,
      appBar: _isLandscape ? null : CustomAppbar(title: widget.title),
      body: SafeArea(child: Center(child: _player())),
    );
  }

  Widget _player() {
    if (_youtube != null) {
      return YoutubePlayer(
        controller: _youtube!,
        aspectRatio: 16 / 9,
        backgroundColor: black,
      );
    }
    final file = _file;
    if (_hasError) {
      return CustomText.kText(
        'Unable to play the video.',
        color: white,
        size: 14,
      );
    }
    if (file == null || !file.value.isInitialized) {
      return AppLoader.widget(color: white);
    }
    return AspectRatio(
      aspectRatio: file.value.aspectRatio,
      child: _FileControls(controller: file),
    );
  }
}

/// Tap to play or pause, with a progress bar that can be dragged.
class _FileControls extends StatelessWidget {
  final VideoPlayerController controller;

  const _FileControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final value = controller.value;
        if (value.isPlaying) return controller.pause();
        if (value.isCompleted) await controller.seekTo(Duration.zero);
        await controller.play();
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(controller),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (_, value, _) => AnimatedOpacity(
              opacity: value.isPlaying ? 0 : 1,
              duration: const Duration(milliseconds: 200),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: black.withValues(alpha: .5),
                child: Icon(
                  value.isCompleted ? Icons.replay : Icons.play_arrow_rounded,
                  size: 38,
                  color: white,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              padding: const EdgeInsets.only(top: 12),
              colors: VideoProgressColors(
                playedColor: AppColors.primary,
                bufferedColor: white.withValues(alpha: .4),
                backgroundColor: white.withValues(alpha: .15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
