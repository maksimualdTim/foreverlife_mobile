import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/data/api_client.dart';
import 'package:foreverlife_mobile/data/miti.dart';
import 'package:foreverlife_mobile/main.dart';
import 'package:foreverlife_mobile/screens/miti_screens.dart';
import 'mock_api_fixture.dart';

/// Shapes of the Laravel MITI API; access is decided there, so the fake
/// answers 403 for the locked category like the server does.
class FakeMitiApi implements MitiApi {
  final List<String> calls = [];

  static const open = MitiCategory(
      id: 1,
      section: MitiSection.learning,
      title: 'О компании',
      requiredRankCode: 'none',
      canAccess: true,
      videosCount: 2,
      totalDurationSeconds: 600,
      completedVideosCount: 1,
      progressPercent: 50);
  static const locked = MitiCategory(
      id: 2,
      section: MitiSection.learning,
      title: 'Основы лидерства',
      requiredRankCode: 'leader',
      canAccess: false,
      videosCount: 1,
      totalDurationSeconds: 120,
      completedVideosCount: 0,
      progressPercent: 0);

  @override
  Future<MitiOverview> overview() async => const MitiOverview(
      rankCode: 'partner',
      stepsTotal: 2,
      stepsCompleted: 1,
      stepsPercent: 50,
      continueWatching: [],
      events: [],
      news: []);

  @override
  Future<List<MitiCategory>> categories(MitiSection section) async =>
      section == MitiSection.learning ? [open, locked] : [];

  @override
  Future<CategoryDetails> category(MitiSection section, int id) async => id == 1
      ? const CategoryDetails(open, [
          MitiVideo(
              id: 10,
              title: 'Приветствие',
              durationSeconds: 300,
              progress: VideoProgress(
                  watchedSeconds: 300, completed: true, percent: 100)),
          MitiVideo(id: 11, title: 'Партнёры', durationSeconds: 300),
        ])
      : const CategoryDetails(locked, [
          MitiVideo(
              id: 20,
              title: 'Лидерство',
              durationSeconds: 120,
              canAccess: false),
        ]);

  @override
  Future<Playback> playback(int videoId) async {
    calls.add('playback:$videoId');
    if (videoId == 20) throw const ApiException(403, 'Forbidden');
    return Playback(
        videoId: videoId,
        categoryId: 1,
        title: 'Партнёры',
        playerUrl: 'https://player.mediadelivery.net/embed/1/x?token=t',
        durationSeconds: 300,
        watchedSeconds: 0,
        completed: false);
  }

  @override
  Future<Playback> firstStepPlayback(int stepId) => playback(10);
  @override
  Future<void> saveProgress(int videoId, int seconds, bool completed) async =>
      calls.add('progress:$videoId:$seconds:$completed');
  @override
  Future<FirstSteps> firstSteps() async =>
      const FirstSteps(items: [], total: 0, completed: 0, percent: 0);
  @override
  Future<List<MaterialCategory>> materialCategories() async => const [
        MaterialCategory(id: 1, title: 'Каталоги', materialsCount: 1),
      ];
  @override
  Future<(MaterialCategory, List<MitiMaterial>)> materialCategory(
          int id) async =>
      (
        const MaterialCategory(id: 1, title: 'Каталоги', materialsCount: 1),
        const [
          MitiMaterial(
              id: 5,
              title: 'Каталог 2026',
              filename: 'catalog.pdf',
              extension: 'pdf',
              size: 2621440)
        ]
      );
  @override
  Future<void> downloadMaterial(int id, File target) async {}
  @override
  Future<Paged<MitiNews>> news({int page = 1}) async => const Paged([], 1);
  @override
  Future<MitiNews> newsItem(int id) => throw UnimplementedError();
  @override
  Future<Paged<MitiEvent>> events({int page = 1}) async => const Paged([], 1);
}

Future<void> openMiti(WidgetTester tester, FakeMitiApi api) async {
  await tester.pumpWidget(
      ForeverLifeApp(repository: const MockForeverApi(), mitiApi: api));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Меню').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Обучение MITI'));
  await tester.pumpAndSettle();
}

/// Section tiles can sit under the bottom tab bar in the test viewport.
Future<void> openSection(WidgetTester tester, String key) async {
  tester.widget<InkWell>(find.byKey(ValueKey(key))).onTap!();
}

void main() {
  testWidgets('MITI opens from the menu and shows status and progress',
      (tester) async {
    await openMiti(tester, FakeMitiApi());

    expect(find.text('Обучение MITI'), findsWidgets);
    expect(find.text('Партнер'), findsOneWidget);
    expect(find.text('1 из 2 шагов пройдено'), findsOneWidget);
    expect(find.byKey(const ValueKey('miti-section-learning')), findsOneWidget);
  });

  testWidgets('locked lessons show the rank that opens them and cannot play',
      (tester) async {
    final api = FakeMitiApi();
    await openMiti(tester, api);
    await openSection(tester, 'miti-section-learning');
    await tester.pumpAndSettle();

    expect(find.text('О компании'), findsOneWidget);
    expect(find.text('1 из 2 пройдено'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Основы лидерства'), 300,
        scrollable: find
            .ancestor(
                of: find.text('О компании'), matching: find.byType(Scrollable))
            .first);
    expect(find.text('Откроется со статуса Лидер'), findsOneWidget);
    tester
        .widget<InkWell>(find
            .ancestor(
                of: find.text('Основы лидерства'),
                matching: find.byType(InkWell))
            .first)
        .onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Раздел пока закрыт'), findsOneWidget);
    await tester.tap(find.text('Лидерство'));
    await tester.pumpAndSettle();
    // Locked rows are not tappable: no playback was requested.
    expect(api.calls.where((call) => call.startsWith('playback')), isEmpty);
  });

  testWidgets('a forbidden playback answer is shown instead of a player',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) => const SizedBox.shrink())));
    final api = FakeMitiApi();
    await tester.pumpWidget(
        ForeverLifeApp(repository: const MockForeverApi(), mitiApi: api));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    navigator.push(MaterialPageRoute<void>(
        builder: (_) => MitiPlayerScreen(
            section: MitiSection.learning,
            categoryId: 2,
            videoId: 20,
            onMenu: () {})));
    await tester.pumpAndSettle();

    expect(api.calls, ['playback:20']);
    expect(find.text('Этот урок пока недоступен для вашего статуса.'),
        findsOneWidget);
  });

  testWidgets('materials list their files with size', (tester) async {
    await openMiti(tester, FakeMitiApi());
    await openSection(tester, 'miti-section-materials');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Каталоги'));
    await tester.pumpAndSettle();

    expect(find.text('Каталог 2026'), findsOneWidget);
    expect(find.text('catalog.pdf · 2,5 МБ'), findsOneWidget);
  });

  test('progress formatting and news text', () {
    expect(formatDuration(65), '1:05');
    expect(formatDuration(3725), '1:02:05');
    expect(htmlToText('<p>Привет&nbsp;<b>мир</b></p><ul><li>один</li></ul>'),
        'Привет мир\n\n• один');
  });
}
