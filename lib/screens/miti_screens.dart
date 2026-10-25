import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import '../data/miti.dart';
import '../widgets/bunny_player.dart';
import '../widgets/ui.dart';
import 'api_screens.dart';

/// MITI learning module inside the personal cabinet, mirroring the website's
/// /office/miti pages. Access and content language are decided by Laravel.

MitiApi mitiOf(BuildContext context) => AppScope.watch(context).miti!;

String _trWith(BuildContext context, String key, Map<String, Object> values) =>
    values.entries.fold(tr(context, key),
        (text, entry) => text.replaceAll('{{${entry.key}}}', '${entry.value}'));

String formatDuration(int seconds) {
  final total = seconds < 0 ? 0 : seconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final rest = (total % 60).toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:$rest'
      : '$minutes:$rest';
}

String rankName(BuildContext context, String code) =>
    tr(context, 'office.status.ranks.$code');

Route<void> _route(Widget page) =>
    CupertinoPageRoute<void>(builder: (_) => page);

/// Loads data for a MITI page, reloads when the app language changes (the
/// content language follows it) and offers pull-to-refresh and retry.
class MitiPage<T> extends StatefulWidget {
  const MitiPage(
      {super.key,
      required this.onMenu,
      required this.load,
      required this.builder,
      this.back = true});
  final VoidCallback onMenu;
  final Future<T> Function(MitiApi api) load;
  final List<Widget> Function(BuildContext context, T data, VoidCallback reload)
      builder;
  final bool back;
  @override
  State<MitiPage<T>> createState() => _MitiPageState<T>();
}

class _MitiPageState<T> extends State<MitiPage<T>> {
  Future<T>? pending;
  AppLanguage? language;

  void reload() => setState(() => pending = widget.load(mitiOf(context)));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = AppScope.watch(context).language;
    if (pending == null || language != current) {
      language = current;
      pending = widget.load(mitiOf(context));
    }
  }

  @override
  Widget build(BuildContext context) => Material(
        color: C.bg,
        child: Column(children: [
          AppTopBar(onMenu: widget.onMenu),
          Expanded(
            child: FutureBuilder<T>(
              future: pending,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      children: [
                        if (widget.back && Navigator.of(context).canPop())
                          const BackLabel(labelKey: 'miti.back'),
                        const SizedBox(height: 120),
                        RetryNotice(
                            error: _message(context, snapshot.error!),
                            onRetry: reload),
                      ]);
                }
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator(color: C.purple));
                }
                return RefreshIndicator(
                  color: C.purple,
                  onRefresh: () async {
                    reload();
                    await pending;
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    children: [
                      if (widget.back && Navigator.of(context).canPop())
                        const BackLabel(labelKey: 'miti.back'),
                      ...widget.builder(context, snapshot.data as T, reload),
                    ],
                  ),
                );
              },
            ),
          ),
        ]),
      );
}

String _message(BuildContext context, Object error) =>
    error is ApiException && error.status == 403
        ? tr(context, 'miti.forbidden')
        : error.toString();

// ---------------------------------------------------------------------------
// Building blocks
// ---------------------------------------------------------------------------

class MitiProgressBar extends StatelessWidget {
  const MitiProgressBar(this.percent, {super.key, this.light = false});
  final int percent;
  final bool light;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: percent.clamp(0, 100) / 100,
          minHeight: 7,
          backgroundColor: light ? Colors.white24 : C.lavenderSoft,
          color: light ? C.gold : C.purple,
        ),
      );
}

/// Network cover with the brand gradient as placeholder.
class MitiCover extends StatelessWidget {
  const MitiCover(this.url, {super.key, this.radius = 14, this.child});
  final String? url;
  final double radius;
  final Widget? child;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(fit: StackFit.expand, children: [
            const DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFF5A2A72), Color(0xFF723C90)]))),
            if (url != null)
              Image.network(url!,
                  // Bunny's pull zone refuses requests without a referrer.
                  headers: const {'Referer': '$playerOrigin/'},
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            if (child != null) child!,
          ]),
        ),
      );
}

class _DurationTag extends StatelessWidget {
  const _DurationTag(this.seconds);
  final int seconds;
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomRight,
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(5)),
          child: Text(formatDuration(seconds),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700)),
        ),
      );
}

class LockedNotice extends StatelessWidget {
  const LockedNotice(this.rankCode, {super.key});
  final String rankCode;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xFFFBF3E4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.gold.withValues(alpha: .45))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.lock_outline, color: Color(0xFF8A5A0B), size: 20),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(tr(context, 'miti.lockedTitle'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: Color(0xFF8A5A0B))),
                const SizedBox(height: 2),
                Text(
                    _trWith(context, 'miti.lockedDescription',
                        {'rank': rankName(context, rankCode)}),
                    style: const TextStyle(color: Color(0xFF8A5A0B))),
              ])),
        ]),
      );
}

/// One video: number, cover with duration, title, progress and state icon.
class MitiVideoRow extends StatelessWidget {
  const MitiVideoRow(
      {super.key,
      required this.video,
      required this.index,
      required this.locked,
      this.current = false,
      this.onTap});
  final MitiVideo video;
  final int index;
  final bool locked, current;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final done = video.progress?.completed ?? false;
    return Material(
      color: current ? C.lavender : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: locked ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            SizedBox(
                width: 22,
                child: Text('$index',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: C.muted, fontWeight: FontWeight.w700))),
            const SizedBox(width: 8),
            SizedBox(
                width: 112,
                child: MitiCover(video.thumbnailUrl,
                    radius: 10, child: _DurationTag(video.durationSeconds))),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: C.ink)),
                  if (video.progress != null && !done) ...[
                    const SizedBox(height: 8),
                    MitiProgressBar(video.progress!.percent),
                  ],
                ])),
            const SizedBox(width: 8),
            Icon(
                locked
                    ? Icons.lock_outline
                    : done
                        ? Icons.check_circle
                        : Icons.play_circle_outline,
                color: locked
                    ? C.muted
                    : done
                        ? C.green
                        : C.purple,
                size: 24,
                semanticLabel: locked
                    ? tr(context, 'miti.locked')
                    : done
                        ? tr(context, 'miti.watched')
                        : null),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

class MitiHomeScreen extends StatelessWidget {
  const MitiHomeScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;

  static const sections = <(String, IconData)>[
    ('firstSteps', Icons.format_list_numbered),
    ('learning', Icons.school_outlined),
    ('media', Icons.movie_outlined),
    ('materials', Icons.folder_open_outlined),
    ('news', Icons.newspaper_outlined),
    ('events', Icons.event_outlined),
  ];

  Widget _sectionPage(String key) => switch (key) {
        'firstSteps' => MitiFirstStepsScreen(onMenu: onMenu),
        'learning' =>
          MitiSectionScreen(section: MitiSection.learning, onMenu: onMenu),
        'media' =>
          MitiSectionScreen(section: MitiSection.media, onMenu: onMenu),
        'materials' => MitiMaterialsScreen(onMenu: onMenu),
        'news' => MitiNewsScreen(onMenu: onMenu),
        _ => MitiEventsScreen(onMenu: onMenu),
      };

  @override
  Widget build(BuildContext context) => MitiPage<MitiOverview>(
        onMenu: onMenu,
        back: false,
        load: (api) => api.overview(),
        builder: (context, overview, _) {
          void open(Widget page) => Navigator.of(context).push(_route(page));
          return [
            ScreenTitle(tr(context, 'miti.title'),
                subtitle: tr(context, 'miti.home.subtitle')),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF5A2A72), Color(0xFF723C90)]),
                  borderRadius: BorderRadius.circular(20)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_list_numbered,
                        color: Colors.white, size: 26),
                    const SizedBox(height: 10),
                    Text(tr(context, 'miti.firstSteps.title'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(tr(context, 'miti.firstSteps.description'),
                        style: const TextStyle(color: Colors.white70)),
                    if (overview.stepsTotal > 0) ...[
                      const SizedBox(height: 14),
                      MitiProgressBar(overview.stepsPercent, light: true),
                      const SizedBox(height: 6),
                      Text(
                          _trWith(context, 'miti.firstSteps.stepsCompleted', {
                            'completed': overview.stepsCompleted,
                            'total': overview.stepsTotal
                          }),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    ],
                    const SizedBox(height: 14),
                    PrimaryButton(
                        inverse: true,
                        label: overview.stepsCompleted > 0
                            ? tr(context, 'miti.continue')
                            : tr(context, 'miti.home.start'),
                        onTap: () =>
                            open(MitiFirstStepsScreen(onMenu: onMenu))),
                  ]),
            ),
            const SizedBox(height: 12),
            WhiteCard(
              child: Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(tr(context, 'miti.home.status'),
                          style: const TextStyle(
                              color: C.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(rankName(context, overview.rankCode),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(tr(context, 'miti.home.statusHelp'),
                          style: const TextStyle(color: C.muted, fontSize: 13)),
                    ])),
                const Icon(Icons.workspace_premium_outlined,
                    color: C.purple, size: 32),
              ]),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.9,
              children: [
                for (final (key, icon) in sections)
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: ValueKey('miti-section-$key'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => open(_sectionPage(key)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                      color: C.lavender,
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Icon(icon, color: C.purple, size: 20)),
                              Text(tr(context, 'miti.nav.$key'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5)),
                            ]),
                      ),
                    ),
                  ),
              ],
            ),
            if (overview.continueWatching.isNotEmpty) ...[
              const SizedBox(height: 22),
              SectionTitle(tr(context, 'miti.home.continueWatching')),
              const SizedBox(height: 10),
              SizedBox(
                height: 190,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: overview.continueWatching.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final video = overview.continueWatching[index];
                    return SizedBox(
                      width: 220,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => open(MitiPlayerScreen(
                            section: video.section ?? MitiSection.learning,
                            categoryId: video.categoryId ?? 0,
                            videoId: video.id,
                            onMenu: onMenu)),
                        child: WhiteCard(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MitiCover(video.thumbnailUrl,
                                    radius: 10,
                                    child: _DurationTag(video.durationSeconds)),
                                const SizedBox(height: 8),
                                Text(video.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                const Spacer(),
                                MitiProgressBar(video.progress?.percent ?? 0),
                              ]),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 22),
            SectionTitle(tr(context, 'miti.home.events'),
                trailing: TextButton(
                    onPressed: () => open(MitiEventsScreen(onMenu: onMenu)),
                    child: Text(tr(context, 'miti.viewAll')))),
            if (overview.events.isEmpty)
              WhiteCard(child: Text(tr(context, 'miti.events.empty')))
            else
              for (final event in overview.events) EventCard(event),
            const SizedBox(height: 18),
            SectionTitle(tr(context, 'miti.home.news'),
                trailing: TextButton(
                    onPressed: () => open(MitiNewsScreen(onMenu: onMenu)),
                    child: Text(tr(context, 'miti.viewAll')))),
            if (overview.news.isEmpty)
              WhiteCard(child: Text(tr(context, 'miti.news.empty')))
            else
              for (final news in overview.news)
                NewsCard(news, onMenu: onMenu, compact: true),
          ];
        },
      );
}

// ---------------------------------------------------------------------------
// Lessons and media
// ---------------------------------------------------------------------------

class MitiSectionScreen extends StatelessWidget {
  const MitiSectionScreen(
      {super.key, required this.section, required this.onMenu});
  final MitiSection section;
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => MitiPage<List<MitiCategory>>(
        onMenu: onMenu,
        load: (api) => api.categories(section),
        builder: (context, categories, _) => [
          ScreenTitle(tr(context, 'miti.${section.name}.title'),
              subtitle: tr(context, 'miti.${section.name}.subtitle')),
          if (categories.isEmpty)
            WhiteCard(child: Text(tr(context, 'miti.${section.name}.empty'))),
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CategoryCard(
                  category: category,
                  onTap: () => Navigator.of(context).push(_route(
                      MitiCategoryScreen(
                          section: section,
                          categoryId: category.id,
                          onMenu: onMenu)))),
            ),
        ],
      );
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});
  final MitiCategory category;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            MitiCover(category.previewUrl,
                radius: 0,
                child: category.canAccess
                    ? null
                    : ColoredBox(
                        color: Colors.black45,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(30)),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.lock_outline,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                  _trWith(context, 'miti.opensAt', {
                                    'rank': rankName(
                                        context, category.requiredRankCode)
                                  }),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                            ]),
                          ),
                        ),
                      )),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.title,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                    if (category.description != null) ...[
                      const SizedBox(height: 4),
                      Text(category.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: C.muted, fontSize: 13)),
                    ],
                    const SizedBox(height: 8),
                    Text(
                        '${_trWith(context, 'miti.videosCount', {
                              'count': category.videosCount
                            })} · ${formatDuration(category.totalDurationSeconds)}',
                        style: const TextStyle(color: C.muted, fontSize: 13)),
                    if (category.canAccess && category.videosCount > 0) ...[
                      const SizedBox(height: 8),
                      MitiProgressBar(category.progressPercent),
                      const SizedBox(height: 4),
                      Text(
                          _trWith(context, 'miti.completedOf', {
                            'completed': category.completedVideosCount,
                            'total': category.videosCount
                          }),
                          style: const TextStyle(color: C.muted, fontSize: 12)),
                    ],
                  ]),
            ),
          ]),
        ),
      );
}

class MitiCategoryScreen extends StatelessWidget {
  const MitiCategoryScreen(
      {super.key,
      required this.section,
      required this.categoryId,
      required this.onMenu});
  final MitiSection section;
  final int categoryId;
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => MitiPage<CategoryDetails>(
        onMenu: onMenu,
        load: (api) => api.category(section, categoryId),
        builder: (context, details, reload) {
          final category = details.category;
          final videos = details.videos;
          final next = videos.firstWhere(
              (video) => video.progress?.completed != true,
              orElse: () => videos.isEmpty
                  ? const MitiVideo(id: 0, title: '', durationSeconds: 0)
                  : videos.first);
          Future<void> play(MitiVideo video) async {
            await Navigator.of(context).push(_route(MitiPlayerScreen(
                section: section,
                categoryId: category.id,
                videoId: video.id,
                onMenu: onMenu)));
            reload();
          }

          return [
            ScreenTitle(category.title, subtitle: category.description),
            if (!category.canAccess) LockedNotice(category.requiredRankCode),
            WhiteCard(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        '${_trWith(context, 'miti.videosCount', {
                              'count': category.videosCount
                            })} · ${formatDuration(category.totalDurationSeconds)}',
                        style: const TextStyle(color: C.muted)),
                    const SizedBox(height: 8),
                    MitiProgressBar(category.progressPercent),
                    const SizedBox(height: 4),
                    Text(
                        _trWith(context, 'miti.completedOf', {
                          'completed': category.completedVideosCount,
                          'total': category.videosCount
                        }),
                        style: const TextStyle(color: C.muted, fontSize: 12)),
                    if (category.canAccess && videos.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      PrimaryButton(
                          icon: Icons.play_arrow_rounded,
                          label: category.completedVideosCount > 0
                              ? tr(context, 'miti.continue')
                              : tr(context, 'miti.startWatching'),
                          onTap: () => play(next)),
                    ],
                  ]),
            ),
            if (videos.isEmpty)
              WhiteCard(child: Text(tr(context, 'miti.emptyCategory')))
            else
              WhiteCard(
                padding: const EdgeInsets.all(6),
                child: Column(children: [
                  for (final (index, video) in videos.indexed)
                    MitiVideoRow(
                        video: video,
                        index: index + 1,
                        locked: !category.canAccess,
                        onTap: () => play(video)),
                ]),
              ),
          ];
        },
      );
}

class _PlayerData {
  const _PlayerData(this.details, this.playback);
  final CategoryDetails details;
  final Playback playback;
}

/// Asks Laravel for a signed player URL (the access check happens there),
/// then plays and saves progress. A video id from another language resolves
/// to the version in the current language.
class MitiPlayerScreen extends StatefulWidget {
  const MitiPlayerScreen(
      {super.key,
      required this.section,
      required this.categoryId,
      required this.videoId,
      required this.onMenu});
  final MitiSection section;
  final int categoryId, videoId;
  final VoidCallback onMenu;
  @override
  State<MitiPlayerScreen> createState() => _MitiPlayerScreenState();
}

class _MitiPlayerScreenState extends State<MitiPlayerScreen> {
  late int videoId = widget.videoId;

  Future<_PlayerData> _load(MitiApi api) async {
    final playback = await api.playback(videoId);
    final details = await api.category(widget.section, playback.categoryId);
    return _PlayerData(details, playback);
  }

  @override
  Widget build(BuildContext context) => MitiPage<_PlayerData>(
        key: ValueKey(videoId),
        onMenu: widget.onMenu,
        load: _load,
        builder: (context, data, _) {
          final api = mitiOf(context);
          final playback = data.playback;
          final videos = data.details.videos;
          final index = videos.indexWhere((v) => v.id == playback.videoId);
          final next = index >= 0 && index + 1 < videos.length
              ? videos[index + 1]
              : null;
          return [
            BunnyPlayer(
                key: ValueKey(playback.playerUrl),
                playerUrl: playback.playerUrl,
                initialSeconds:
                    playback.completed ? 0 : playback.watchedSeconds,
                durationSeconds: playback.durationSeconds,
                onProgress: (seconds, completed) =>
                    api.saveProgress(playback.videoId, seconds, completed)),
            const SizedBox(height: 14),
            Text(playback.title,
                style: Theme.of(context).textTheme.headlineMedium),
            if (playback.description != null) ...[
              const SizedBox(height: 6),
              Text(playback.description!,
                  style: const TextStyle(color: C.muted, fontSize: 15)),
            ],
            if (next != null) ...[
              const SizedBox(height: 14),
              PrimaryButton(
                  inverse: true,
                  icon: Icons.skip_next_rounded,
                  label: '${tr(context, 'miti.player.next')}: ${next.title}',
                  onTap: () => setState(() => videoId = next.id)),
            ],
            const SizedBox(height: 18),
            SectionTitle(data.details.category.title),
            const SizedBox(height: 8),
            WhiteCard(
              padding: const EdgeInsets.all(6),
              child: Column(children: [
                for (final (position, video) in videos.indexed)
                  MitiVideoRow(
                      video: video,
                      index: position + 1,
                      locked: !data.details.category.canAccess,
                      current: video.id == playback.videoId,
                      onTap: () => setState(() => videoId = video.id)),
              ]),
            ),
          ];
        },
      );
}

// ---------------------------------------------------------------------------
// First steps
// ---------------------------------------------------------------------------

class MitiFirstStepsScreen extends StatefulWidget {
  const MitiFirstStepsScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  State<MitiFirstStepsScreen> createState() => _MitiFirstStepsScreenState();
}

class _MitiFirstStepsScreenState extends State<MitiFirstStepsScreen> {
  int? selected;
  Future<Playback>? playback;

  void _select(MitiApi api, int stepId) => setState(() {
        selected = stepId;
        playback = api.firstStepPlayback(stepId);
      });

  @override
  Widget build(BuildContext context) => MitiPage<FirstSteps>(
        onMenu: widget.onMenu,
        load: (api) => api.firstSteps(),
        builder: (context, steps, reload) {
          final api = mitiOf(context);
          if (selected == null && steps.items.isNotEmpty) {
            final first = steps.items.firstWhere(
                (step) => step.video != null && !step.completed,
                orElse: () => steps.items.firstWhere(
                    (step) => step.video != null,
                    orElse: () => steps.items.first));
            if (first.video != null) {
              selected = first.id;
              playback = api.firstStepPlayback(first.id);
            }
          }
          final step = steps.items.where((s) => s.id == selected).firstOrNull;
          return [
            ScreenTitle(tr(context, 'miti.firstSteps.title'),
                subtitle: tr(context, 'miti.firstSteps.description')),
            if (steps.items.isEmpty)
              WhiteCard(child: Text(tr(context, 'miti.firstSteps.empty')))
            else ...[
              if (step?.video != null && playback != null)
                FutureBuilder<Playback>(
                  key: ValueKey(selected),
                  future: playback,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return WhiteCard(
                          child: Text(
                              tr(context, 'miti.firstSteps.videoUnavailable')));
                    }
                    if (!snapshot.hasData) {
                      return const AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Center(
                              child:
                                  CircularProgressIndicator(color: C.purple)));
                    }
                    final signed = snapshot.data!;
                    return BunnyPlayer(
                        key: ValueKey(signed.playerUrl),
                        playerUrl: signed.playerUrl,
                        initialSeconds:
                            signed.completed ? 0 : signed.watchedSeconds,
                        durationSeconds: signed.durationSeconds,
                        onProgress: (seconds, completed) async {
                          await api.saveProgress(
                              signed.videoId, seconds, completed);
                          if (completed && mounted) reload();
                        });
                  },
                ),
              if (step != null) ...[
                const SizedBox(height: 12),
                Text(
                    _trWith(context, 'miti.firstSteps.step',
                        {'number': steps.items.indexOf(step) + 1}),
                    style: const TextStyle(
                        color: C.purple, fontWeight: FontWeight.w700)),
                Text(step.title,
                    style: Theme.of(context).textTheme.headlineMedium),
                if (step.description != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(step.description!,
                          style: const TextStyle(color: C.muted))),
              ],
              const SizedBox(height: 16),
              WhiteCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(context, 'miti.firstSteps.overall'),
                          style: const TextStyle(
                              color: C.muted, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      MitiProgressBar(steps.percent),
                      const SizedBox(height: 4),
                      Text(
                          _trWith(context, 'miti.firstSteps.stepsCompleted', {
                            'completed': steps.completed,
                            'total': steps.total
                          }),
                          style: const TextStyle(color: C.muted, fontSize: 12)),
                      const SizedBox(height: 10),
                      for (final (index, item) in steps.items.indexed)
                        Material(
                          color: item.id == selected
                              ? C.lavender
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: ListTile(
                            enabled: item.video != null,
                            onTap: () => _select(api, item.id),
                            leading: SizedBox(
                                width: 84,
                                child: MitiCover(item.video?.thumbnailUrl,
                                    radius: 8)),
                            title: Text(item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                            subtitle: Text(
                                item.video == null
                                    ? tr(context,
                                        'miti.firstSteps.videoNotSelected')
                                    : '${_trWith(context, 'miti.firstSteps.step', {
                                            'number': index + 1
                                          })} · ${formatDuration(item.video!.durationSeconds)}',
                                style: const TextStyle(fontSize: 12)),
                            trailing: item.completed
                                ? const Icon(Icons.check_circle, color: C.green)
                                : null,
                          ),
                        ),
                    ]),
              ),
            ],
          ];
        },
      );
}

// ---------------------------------------------------------------------------
// Materials
// ---------------------------------------------------------------------------

String formatFileSize(BuildContext context, int bytes) {
  const units = ['b', 'kb', 'mb', 'gb'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final text = unit == 0
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(value < 10 ? 1 : 0);
  return '${text.replaceAll('.', ',')} ${tr(context, 'miti.units.${units[unit]}')}';
}

class MitiMaterialsScreen extends StatelessWidget {
  const MitiMaterialsScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => MitiPage<List<MaterialCategory>>(
        onMenu: onMenu,
        load: (api) => api.materialCategories(),
        builder: (context, categories, _) => [
          ScreenTitle(tr(context, 'miti.materials.title'),
              subtitle: tr(context, 'miti.materials.subtitle')),
          if (categories.isEmpty)
            WhiteCard(child: Text(tr(context, 'miti.materials.empty'))),
          for (final category in categories)
            WhiteCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: EdgeInsets.zero,
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: C.lavender,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.folder_open_outlined,
                        color: C.purple)),
                title: Text(category.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(_trWith(context, 'miti.materials.filesCount',
                    {'count': category.materialsCount})),
                trailing: const Icon(Icons.chevron_right, color: C.muted),
                onTap: () => Navigator.of(context).push(_route(
                    MitiMaterialCategoryScreen(
                        categoryId: category.id, onMenu: onMenu))),
              ),
            ),
        ],
      );
}

class MitiMaterialCategoryScreen extends StatelessWidget {
  const MitiMaterialCategoryScreen(
      {super.key, required this.categoryId, required this.onMenu});
  final int categoryId;
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) =>
      MitiPage<(MaterialCategory, List<MitiMaterial>)>(
        onMenu: onMenu,
        load: (api) => api.materialCategory(categoryId),
        builder: (context, data, _) {
          final (category, materials) = data;
          return [
            ScreenTitle(category.title, subtitle: category.description),
            if (materials.isEmpty)
              WhiteCard(
                  child: Text(tr(context, 'miti.materials.emptyCategory'))),
            for (final material in materials) MaterialTile(material),
          ];
        },
      );
}

/// Downloads a material (the API checks access and streams the file) into
/// the app's temporary folder and hands it to the system viewer/share sheet.
class MaterialTile extends StatefulWidget {
  const MaterialTile(this.material, {super.key});
  final MitiMaterial material;
  @override
  State<MaterialTile> createState() => _MaterialTileState();
}

class _MaterialTileState extends State<MaterialTile> {
  bool busy = false;

  Future<void> _download() async {
    final api = mitiOf(context);
    setState(() => busy = true);
    try {
      final folder = Directory(
          '${Directory.systemTemp.path}/miti-materials/${widget.material.id}');
      await folder.create(recursive: true);
      final name = widget.material.filename.replaceAll(RegExp(r'[/\\]'), '_');
      final file = File('${folder.path}/$name');
      await api.downloadMaterial(widget.material.id, file);
      await const MethodChannel('foreverlife/links')
          .invokeMethod<void>('openFile', file.path);
    } catch (error) {
      if (mounted) {
        showNotice(context,
            message: error is ApiException && error.status == 404
                ? tr(context, 'miti.materials.unavailable')
                : tr(context, 'miti.materials.downloadError'));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final material = widget.material;
    return WhiteCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: C.lavenderSoft, borderRadius: BorderRadius.circular(12)),
          child: Text(material.extension.toUpperCase(),
              style: const TextStyle(
                  color: C.purple, fontWeight: FontWeight.w800, fontSize: 12)),
        ),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(material.title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(
              '${material.filename} · ${formatFileSize(context, material.size)}',
              style: const TextStyle(color: C.muted, fontSize: 12)),
          if (material.description != null)
            Text(material.description!,
                style: const TextStyle(color: C.muted, fontSize: 12)),
        ])),
        IconButton.filledTonal(
          tooltip: tr(context, 'miti.materials.download'),
          onPressed: busy ? null : _download,
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.download_rounded),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// News and events
// ---------------------------------------------------------------------------

/// News HTML is sanitized by Laravel; the app shows it as plain paragraphs.
String htmlToText(String html) => html
    .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'</(p|div|h[1-6])>', caseSensitive: false), '\n\n')
    .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
    .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#039;', "'")
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

class EventCard extends StatelessWidget {
  const EventCard(this.event, {super.key});
  final MitiEvent event;
  @override
  Widget build(BuildContext context) => WhiteCard(
        margin: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: C.lavender, borderRadius: BorderRadius.circular(12)),
              child: Icon(
                  event.online ? Icons.videocam_outlined : Icons.place_outlined,
                  color: C.purple)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(event.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                    '${officeDate(event.startsAt, withTime: true)} · ${tr(context, event.online ? 'miti.events.online' : 'miti.events.offline')}',
                    style: const TextStyle(color: C.muted, fontSize: 12.5)),
              ])),
          if (event.joinUrl != null)
            TextButton(
                onPressed: () async {
                  try {
                    await openExternal(event.joinUrl!);
                  } catch (error) {
                    if (context.mounted) notice(context, error);
                  }
                },
                child: Text(tr(context, 'miti.events.join'))),
        ]),
      );
}

class NewsCard extends StatelessWidget {
  const NewsCard(this.news,
      {super.key, required this.onMenu, this.compact = false});
  final MitiNews news;
  final VoidCallback onMenu;
  final bool compact;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () => Navigator.of(context).push(
                _route(MitiNewsItemScreen(newsId: news.id, onMenu: onMenu))),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                if (!compact || news.previewUrl != null)
                  SizedBox(
                      width: 110,
                      child: MitiCover(news.previewUrl, radius: 10)),
                if (!compact || news.previewUrl != null)
                  const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      if (news.publishedAt != null)
                        Text(officeDate(news.publishedAt!),
                            style:
                                const TextStyle(color: C.muted, fontSize: 12)),
                      Text(news.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (!compact && news.excerpt.isNotEmpty)
                        Text(news.excerpt,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(color: C.muted, fontSize: 13)),
                    ])),
              ]),
            ),
          ),
        ),
      );
}

class _PagedList<T> extends StatefulWidget {
  const _PagedList(
      {super.key,
      required this.onMenu,
      required this.titleKey,
      required this.emptyKey,
      required this.load,
      required this.item});
  final VoidCallback onMenu;
  final String titleKey, emptyKey;
  final Future<Paged<T>> Function(MitiApi api, int page) load;
  final Widget Function(T item) item;
  @override
  State<_PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<_PagedList<T>> {
  int page = 1;
  @override
  Widget build(BuildContext context) => MitiPage<Paged<T>>(
        key: ValueKey(page),
        onMenu: widget.onMenu,
        load: (api) => widget.load(api, page),
        builder: (context, data, _) => [
          ScreenTitle(tr(context, widget.titleKey)),
          if (data.items.isEmpty)
            WhiteCard(child: Text(tr(context, widget.emptyKey))),
          for (final item in data.items) widget.item(item),
          if (data.lastPage > 1)
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(
                  onPressed: page > 1 ? () => setState(() => page--) : null,
                  icon: const Icon(Icons.chevron_left)),
              Text('$page / ${data.lastPage}'),
              IconButton(
                  onPressed: page < data.lastPage
                      ? () => setState(() => page++)
                      : null,
                  icon: const Icon(Icons.chevron_right)),
            ]),
        ],
      );
}

class MitiNewsScreen extends StatelessWidget {
  const MitiNewsScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => _PagedList<MitiNews>(
      onMenu: onMenu,
      titleKey: 'miti.news.title',
      emptyKey: 'miti.news.empty',
      load: (api, page) => api.news(page: page),
      item: (news) => NewsCard(news, onMenu: onMenu));
}

class MitiNewsItemScreen extends StatelessWidget {
  const MitiNewsItemScreen(
      {super.key, required this.newsId, required this.onMenu});
  final int newsId;
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => MitiPage<MitiNews>(
        onMenu: onMenu,
        load: (api) => api.newsItem(newsId),
        builder: (context, news, _) => [
          if (news.publishedAt != null)
            Text(officeDate(news.publishedAt!),
                style: const TextStyle(color: C.muted)),
          const SizedBox(height: 4),
          Text(news.title, style: Theme.of(context).textTheme.headlineMedium),
          if (news.previewUrl != null) ...[
            const SizedBox(height: 14),
            MitiCover(news.previewUrl),
          ],
          const SizedBox(height: 14),
          SelectableText(htmlToText(news.content ?? ''),
              style: const TextStyle(fontSize: 16, height: 1.45)),
        ],
      );
}

class MitiEventsScreen extends StatelessWidget {
  const MitiEventsScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => _PagedList<MitiEvent>(
      onMenu: onMenu,
      titleKey: 'miti.events.title',
      emptyKey: 'miti.events.empty',
      load: (api, page) => api.events(page: page),
      item: (event) => EventCard(event));
}
