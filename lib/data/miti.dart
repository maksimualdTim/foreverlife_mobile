import 'dart:io';

import 'api_client.dart';

/// MITI learning module: typed data from Laravel `/api/v1/miti/*`.
/// Laravel decides access (rank, override) and content language (X-Locale);
/// the app only shows what it is given and never builds video URLs itself.

enum MitiSection { learning, media }

int _int(dynamic value) => (value as num?)?.toInt() ?? 0;
String? _text(dynamic value) =>
    value == null || value.toString().isEmpty ? null : value.toString();

class VideoProgress {
  const VideoProgress(
      {required this.watchedSeconds,
      required this.completed,
      required this.percent});
  final int watchedSeconds, percent;
  final bool completed;
  static VideoProgress? fromJson(dynamic json) => json is! JsonMap
      ? null
      : VideoProgress(
          watchedSeconds: _int(json['watched_seconds']),
          completed: json['completed'] == true,
          percent: _int(json['percent']));
}

class MitiVideo {
  const MitiVideo(
      {required this.id,
      required this.title,
      this.description,
      required this.durationSeconds,
      this.thumbnailUrl,
      this.progress,
      this.canAccess = true,
      this.section,
      this.categoryId,
      this.categoryTitle});
  final int id, durationSeconds;
  final String title;
  final String? description, thumbnailUrl, categoryTitle;
  final VideoProgress? progress;
  final bool canAccess;
  final MitiSection? section;
  final int? categoryId;

  factory MitiVideo.fromJson(JsonMap json) => MitiVideo(
      id: _int(json['id']),
      title: json['title']?.toString() ?? '',
      description: _text(json['description']),
      durationSeconds: _int(json['duration_seconds']),
      thumbnailUrl: _text(json['thumbnail_url']),
      progress: VideoProgress.fromJson(json['progress']),
      canAccess: json['can_access'] != false,
      section: json['section'] == 'media'
          ? MitiSection.media
          : json['section'] == 'learning'
              ? MitiSection.learning
              : null,
      categoryId: (json['category_id'] as num?)?.toInt(),
      categoryTitle: _text(json['category_title']));
}

class MitiCategory {
  const MitiCategory(
      {required this.id,
      required this.section,
      required this.title,
      this.description,
      this.previewUrl,
      required this.requiredRankCode,
      required this.canAccess,
      required this.videosCount,
      required this.totalDurationSeconds,
      required this.completedVideosCount,
      required this.progressPercent});
  final int id,
      videosCount,
      totalDurationSeconds,
      completedVideosCount,
      progressPercent;
  final MitiSection section;
  final String title, requiredRankCode;
  final String? description, previewUrl;
  final bool canAccess;

  factory MitiCategory.fromJson(JsonMap json) => MitiCategory(
      id: _int(json['id']),
      section:
          json['section'] == 'media' ? MitiSection.media : MitiSection.learning,
      title: json['title']?.toString() ?? '',
      description: _text(json['description']),
      previewUrl: _text(json['preview_url']),
      requiredRankCode: json['required_rank_code']?.toString() ?? 'none',
      canAccess: json['can_access'] == true,
      videosCount: _int(json['videos_count']),
      totalDurationSeconds: _int(json['total_duration_seconds']),
      completedVideosCount: _int(json['completed_videos_count']),
      progressPercent: _int(json['progress_percent']));
}

class CategoryDetails {
  const CategoryDetails(this.category, this.videos);
  final MitiCategory category;
  final List<MitiVideo> videos;
}

/// A signed, short-lived Bunny player URL for one video.
class Playback {
  const Playback(
      {required this.videoId,
      required this.categoryId,
      required this.title,
      this.description,
      required this.playerUrl,
      required this.durationSeconds,
      required this.watchedSeconds,
      required this.completed});
  final int videoId, categoryId, durationSeconds, watchedSeconds;
  final String title, playerUrl;
  final String? description;
  final bool completed;

  factory Playback.fromJson(JsonMap json) => Playback(
      videoId: _int(json['video_id']),
      categoryId: _int(json['category_id']),
      title: json['title']?.toString() ?? '',
      description: _text(json['description']),
      playerUrl: json['player_url'].toString(),
      durationSeconds: _int(json['duration_seconds']),
      watchedSeconds: _int(json['watched_seconds']),
      completed: json['completed'] == true);
}

class FirstStep {
  const FirstStep(
      {required this.id,
      required this.title,
      this.description,
      this.video,
      required this.completed});
  final int id;
  final String title;
  final String? description;
  final MitiVideo? video;
  final bool completed;
}

class FirstSteps {
  const FirstSteps(
      {required this.items,
      required this.total,
      required this.completed,
      required this.percent});
  final List<FirstStep> items;
  final int total, completed, percent;
}

class MaterialCategory {
  const MaterialCategory(
      {required this.id,
      required this.title,
      this.description,
      required this.materialsCount});
  final int id, materialsCount;
  final String title;
  final String? description;
  factory MaterialCategory.fromJson(JsonMap json) => MaterialCategory(
      id: _int(json['id']),
      title: json['title']?.toString() ?? '',
      description: _text(json['description']),
      materialsCount: _int(json['materials_count']));
}

class MitiMaterial {
  const MitiMaterial(
      {required this.id,
      required this.title,
      this.description,
      required this.filename,
      required this.extension,
      required this.size});
  final int id, size;
  final String title, filename, extension;
  final String? description;
  factory MitiMaterial.fromJson(JsonMap json) => MitiMaterial(
      id: _int(json['id']),
      title: json['title']?.toString() ?? '',
      description: _text(json['description']),
      filename: json['original_filename']?.toString() ?? 'file',
      extension: json['file_extension']?.toString() ?? '',
      size: _int(json['file_size']));
}

class MitiNews {
  const MitiNews(
      {required this.id,
      required this.title,
      this.previewUrl,
      required this.excerpt,
      this.content,
      this.publishedAt});
  final int id;
  final String title, excerpt;
  final String? previewUrl, content;
  final DateTime? publishedAt;
  factory MitiNews.fromJson(JsonMap json) => MitiNews(
      id: _int(json['id']),
      title: json['title']?.toString() ?? '',
      previewUrl: _text(json['preview_url']),
      excerpt: json['excerpt']?.toString() ?? '',
      content: _text(json['content']),
      publishedAt: DateTime.tryParse(json['published_at']?.toString() ?? ''));
}

class MitiEvent {
  const MitiEvent(
      {required this.id,
      required this.title,
      required this.online,
      required this.startsAt,
      this.joinUrl});
  final int id;
  final String title;
  final bool online;
  final DateTime startsAt;
  final String? joinUrl;
  factory MitiEvent.fromJson(JsonMap json) => MitiEvent(
      id: _int(json['id']),
      title: json['title']?.toString() ?? '',
      online: json['event_type'] == 'online',
      startsAt: DateTime.parse(json['starts_at'].toString()),
      joinUrl: _text(json['join_url']));
}

class MitiOverview {
  const MitiOverview(
      {required this.rankCode,
      required this.stepsTotal,
      required this.stepsCompleted,
      required this.stepsPercent,
      required this.continueWatching,
      required this.events,
      required this.news});
  final String rankCode;
  final int stepsTotal, stepsCompleted, stepsPercent;
  final List<MitiVideo> continueWatching;
  final List<MitiEvent> events;
  final List<MitiNews> news;
}

class Paged<T> {
  const Paged(this.items, this.lastPage);
  final List<T> items;
  final int lastPage;
}

/// Screens depend on this interface; tests inject a fake.
abstract class MitiApi {
  Future<MitiOverview> overview();
  Future<List<MitiCategory>> categories(MitiSection section);
  Future<CategoryDetails> category(MitiSection section, int id);
  Future<Playback> playback(int videoId);
  Future<Playback> firstStepPlayback(int stepId);
  Future<void> saveProgress(int videoId, int seconds, bool completed);
  Future<FirstSteps> firstSteps();
  Future<List<MaterialCategory>> materialCategories();
  Future<(MaterialCategory, List<MitiMaterial>)> materialCategory(int id);
  Future<void> downloadMaterial(int id, File target);
  Future<Paged<MitiNews>> news({int page = 1});
  Future<MitiNews> newsItem(int id);
  Future<Paged<MitiEvent>> events({int page = 1});
}

class LaravelMitiApi implements MitiApi {
  LaravelMitiApi(this.client);
  final ApiClient client;

  List<T> _list<T>(dynamic rows, T Function(JsonMap) map) =>
      (rows as List? ?? const []).map((row) => map(row as JsonMap)).toList();

  @override
  Future<MitiOverview> overview() async {
    final data = await client.get('/miti/overview');
    final steps = data['first_steps'] as JsonMap? ?? const {};
    return MitiOverview(
        rankCode: data['rank_code']?.toString() ?? 'none',
        stepsTotal: _int(steps['total']),
        stepsCompleted: _int(steps['completed']),
        stepsPercent: _int(steps['percent']),
        continueWatching: _list(data['continue_watching'], MitiVideo.fromJson),
        events: _list(data['events'], MitiEvent.fromJson),
        news: _list(data['news'], MitiNews.fromJson));
  }

  @override
  Future<List<MitiCategory>> categories(MitiSection section) async {
    final data = await client.get('/miti/${section.name}/categories');
    return _list(data['categories'], MitiCategory.fromJson);
  }

  @override
  Future<CategoryDetails> category(MitiSection section, int id) async {
    final data = await client.get('/miti/${section.name}/categories/$id');
    return CategoryDetails(MitiCategory.fromJson(data['category'] as JsonMap),
        _list(data['videos'], MitiVideo.fromJson));
  }

  @override
  Future<Playback> playback(int videoId) async =>
      Playback.fromJson((await client.request(
          'POST', '/miti/videos/$videoId/playback'))['playback'] as JsonMap);

  @override
  Future<Playback> firstStepPlayback(int stepId) async =>
      Playback.fromJson((await client.request(
              'POST', '/miti/first-steps/$stepId/playback'))['playback']
          as JsonMap);

  @override
  Future<void> saveProgress(int videoId, int seconds, bool completed) =>
      client.request('PUT', '/miti/videos/$videoId/progress',
          data: {'watched_seconds': seconds, 'completed': completed});

  @override
  Future<FirstSteps> firstSteps() async {
    final data = await client.get('/miti/first-steps');
    return FirstSteps(
        items: _list(
            data['items'],
            (row) => FirstStep(
                id: _int(row['id']),
                title: row['title']?.toString() ?? '',
                description: _text(row['description']),
                video: row['video'] is JsonMap
                    ? MitiVideo.fromJson(row['video'] as JsonMap)
                    : null,
                completed: row['completed'] == true)),
        total: _int(data['total']),
        completed: _int(data['completed']),
        percent: _int(data['percent']));
  }

  @override
  Future<List<MaterialCategory>> materialCategories() async {
    final data = await client.get('/miti/material-categories');
    return _list(data['categories'], MaterialCategory.fromJson);
  }

  @override
  Future<(MaterialCategory, List<MitiMaterial>)> materialCategory(
      int id) async {
    final data = await client.get('/miti/material-categories/$id');
    return (
      MaterialCategory.fromJson(data['category'] as JsonMap),
      _list(data['materials'], MitiMaterial.fromJson)
    );
  }

  @override
  Future<void> downloadMaterial(int id, File target) =>
      client.download('/miti/materials/$id/download', target);

  @override
  Future<Paged<MitiNews>> news({int page = 1}) async {
    final data = (await client.get('/miti/news?page=$page'))['news'] as JsonMap;
    return Paged(
        _list(data['data'], MitiNews.fromJson), _int(data['last_page']));
  }

  @override
  Future<MitiNews> newsItem(int id) async => MitiNews.fromJson(
      (await client.get('/miti/news/$id'))['news'] as JsonMap);

  @override
  Future<Paged<MitiEvent>> events({int page = 1}) async {
    final data =
        (await client.get('/miti/events?page=$page'))['events'] as JsonMap;
    return Paged(
        _list(data['data'], MitiEvent.fromJson), _int(data['last_page']));
  }
}
