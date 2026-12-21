class VideoModel {
  final int id;
  final String category;
  final String youtuberName;
  final String title;
  final String? videoFile;
  final String? videoUrl;
  final String? thumbnail;
  final int sortOrder;
  final bool isActive;

  const VideoModel({
    required this.id,
    required this.category,
    required this.youtuberName,
    required this.title,
    this.videoFile,
    this.videoUrl,
    this.thumbnail,
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) => VideoModel(
    id: json['id'] ?? 0,
    category: json['category'] ?? '',
    youtuberName: json['youtuber_name'] ?? '',
    title: json['title'] ?? '',
    videoFile: json['video_file'],
    videoUrl: json['video_url'],
    thumbnail: json['thumbnail'],
    sortOrder: json['sort_order'] ?? 0,
    isActive: json['is_active'] ?? true,
  );

  /// youtu.be/ID, watch?v=ID, shorts/ID, embed/ID sab handle karta hai
  String? get youtubeId {
    final url = videoUrl;
    if (url == null || url.isEmpty) return null;
    final match = RegExp(
      r'(?:youtu\.be/|youtube\.com/(?:watch\?v=|shorts/|embed/|live/))([\w-]{11})',
    ).firstMatch(url);
    return match?.group(1);
  }

  /// API ka thumbnail null ho to YouTube ka auto thumbnail use hoga
  String? get thumbnailUrl {
    if (thumbnail != null && thumbnail!.isNotEmpty) return thumbnail;
    final id = youtubeId;
    return id == null ? null : 'https://img.youtube.com/vi/$id/hqdefault.jpg';
  }
}
