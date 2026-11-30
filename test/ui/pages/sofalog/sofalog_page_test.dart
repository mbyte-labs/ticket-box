import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:ticketbox/database/key_value_store/key_value_store.dart';
import 'package:ticketbox/database/key_value_store/keys/up_next_to_watch_properties_key.dart';
import 'package:ticketbox/service/screen_size_util.dart';
import 'package:ticketbox/ui/pages/sofalog/sofalog_page.dart';
import 'package:ticketbox/ui/pages/up_next_to_watch/common/end_of_maintenance_banner/end_of_maintenance_banner.dart';
import 'package:ticketbox/ui/pages/up_next_to_watch/common/end_of_maintenance_banner/end_of_maintenance_banner_bloc.dart';
import 'package:ticketbox/ui/routes.dart';

const _label = 'TICKET BOX IS NO LONGER MAINTAINED';

/// Pumps a small router: the banner at `/` (as Up Next shows it, refreshed on entry), the real
/// Sofalog page and a stub Settings page.
Future<void> _pump(WidgetTester tester, {DateTime Function()? now}) async {
  tester.view.physicalSize = const Size(411.42, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => BlocProvider(
          create: (context) => EndOfMaintenanceBannerBloc(now: now)..refresh(),
          child: const Scaffold(body: EndOfMaintenanceBanner()),
        ),
      ),
      GoRoute(name: Routes.sofalog, path: '/sofalog', builder: (context, state) => const SofalogPage()),
      GoRoute(
        name: Routes.settings,
        path: '/settings',
        builder: (context, state) => const Scaffold(body: Text('settings stub')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => ScreenSizeUtil.initWithShortestSize(411.42));

  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() async {
    // KeyValueStore.instance() registers itself in GetIt.
    await GetIt.I.reset();
  });

  testWidgets('the banner says the app is no longer maintained and has no close button', (tester) async {
    await _pump(tester);

    expect(find.text(_label), findsOneWidget);
    expect(find.textContaining('Sofalog'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('tapping the banner opens the page that explains the move', (tester) async {
    await _pump(tester);

    await tester.tap(find.byType(EndOfMaintenanceBanner));
    await tester.pumpAndSettle();

    expect(find.text('Moving to Sofalog'), findsOneWidget);
    expect(find.text(_label), findsOneWidget);
    expect(find.text('SOFALOG CONTINUES IT'), findsOneWidget);
    expect(find.text('TAKE YOUR DATA WITH YOU'), findsOneWidget);
    expect(find.textContaining('fully open source'), findsOneWidget);
    expect(find.textContaining('Backup account'), findsOneWidget);
    expect(find.text('Get Sofalog on Google Play'), findsOneWidget);
  });

  testWidgets('a tapped banner is gone on the way back', (tester) async {
    await _pump(tester);
    await tester.tap(find.byType(EndOfMaintenanceBanner));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text(_label), findsNothing);
    expect(await KeyValueStore.instance().getInt(UpNextToWatchPropertiesKeys.endOfMaintenanceBannerTappedAtMs), isNotNull);
  });

  testWidgets('the backup button leads to Settings', (tester) async {
    await _pump(tester);
    await tester.tap(find.byType(EndOfMaintenanceBanner));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open Settings to back up'));
    await tester.tap(find.text('Open Settings to back up'));
    await tester.pumpAndSettle();

    expect(find.text('settings stub'), findsOneWidget);
  });

  group('EndOfMaintenanceBannerBloc', () {
    final tappedAt = DateTime(2026, 11, 30, 12);

    Future<bool> visibleAt(DateTime now) async {
      final bloc = EndOfMaintenanceBannerBloc(now: () => now);
      addTearDown(bloc.close);
      await bloc.refresh();
      return bloc.state.visible;
    }

    Future<void> tap() async {
      final bloc = EndOfMaintenanceBannerBloc(now: () => tappedAt);
      await bloc.refresh();
      expect(bloc.state.visible, isTrue);
      await bloc.hideForAWeek();
      expect(bloc.state.visible, isFalse);
      await bloc.close();
    }

    test('stays hidden for a week after a tap, then returns', () async {
      await tap();

      expect(await visibleAt(tappedAt.add(const Duration(days: 6, hours: 23))), isFalse);
      expect(await visibleAt(tappedAt.add(const Duration(days: 7))), isTrue);
    });

    test('a second tap hides it for another week', () async {
      await tap();
      final secondTap = tappedAt.add(const Duration(days: 8));
      final bloc = EndOfMaintenanceBannerBloc(now: () => secondTap);
      await bloc.hideForAWeek();
      await bloc.close();

      expect(await visibleAt(secondTap.add(const Duration(days: 6))), isFalse);
      expect(await visibleAt(secondTap.add(const Duration(days: 7))), isTrue);
    });

    test('shows when the clock was moved back before the tap', () async {
      await tap();

      expect(await visibleAt(tappedAt.subtract(const Duration(days: 1))), isTrue);
    });
  });
}
