import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/app_state.dart';
import 'core/theme.dart';
import 'screens/api_screens.dart';
import 'screens/balance_screen.dart';
import 'screens/payouts_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/tree_settings.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/menu_drawer.dart';
import 'widgets/ui.dart';
import 'screens/auth_screen.dart';
import 'data/api_contract.dart';
import 'data/api_client.dart';
import 'data/miti.dart';
import 'screens/miti_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: C.surface,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const ForeverLifeApp());
}

class ForeverLifeApp extends StatefulWidget {
  const ForeverLifeApp(
      {super.key, this.repository, this.apiClient, this.mitiApi});
  final ForeverApi? repository;
  final ApiClient? apiClient;
  final MitiApi? mitiApi;
  @override
  State<ForeverLifeApp> createState() => _ForeverLifeAppState();
}

class _ForeverLifeAppState extends State<ForeverLifeApp> {
  late final AppController controller;
  @override
  void initState() {
    super.initState();
    controller = AppController(
        repository: widget.repository,
        apiClient: widget.apiClient,
        mitiApi: widget.mitiApi);
    controller.initialize();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Forever Life',
        theme: appTheme(),
        debugShowCheckedModeBanner: false,
        builder: (context, child) =>
            AppScope(notifier: controller, child: child!),
        home: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              if (!controller.initialized) {
                return const Scaffold(
                    body: Center(child: CircularProgressIndicator()));
              }
              if (controller.startupError != null) {
                return Scaffold(
                    body: Center(
                        child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(controller.startupError!),
                                  TextButton(
                                      onPressed: controller.initialize,
                                      child: const Text('Повторить'))
                                ]))));
              }
              return controller.authenticated
                  ? const HomeShell()
                  : AuthScreen(
                      client: controller.client!,
                      onAuthenticated: controller.authenticate);
            }),
      );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();
  final _selection = ValueNotifier<(int, String?)>((0, null));
  final Set<int> visitedTabs = {0};
  // Bumped on every visit so the cart tab reloads its server quote.
  int _cartVisit = 0;
  final _menuOpen = ValueNotifier(false);
  bool get menuOpen => _menuOpen.value;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.watch(context).refreshNotificationCount();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppScope.watch(context).refreshNotificationCount();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _selection.dispose();
    _menuOpen.dispose();
    super.dispose();
  }

  void _selectTab(int value) {
    _navigator.currentState?.popUntil((route) => route.isFirst);
    visitedTabs.add(value);
    if (value == ForeverBottomBar.cartIndex) _cartVisit++;
    _selection.value = (value, null);
    setState(() => _menuOpen.value = false);
  }

  void _openMenu() => setState(() => _menuOpen.value = true);
  void _closeMenu() => setState(() => _menuOpen.value = false);
  void _openSection(String key) {
    _navigator.currentState?.popUntil((route) => route.isFirst);
    _selection.value = (_selection.value.$1, key);
    setState(() => _menuOpen.value = false);
  }

  Widget _content(int selectedTab, String? openedSection) => Column(children: [
        if (openedSection == 'settings')
          Expanded(child: SettingsScreen(onMenu: _openMenu))
        else if (openedSection == 'miti')
          Expanded(child: MitiHomeScreen(onMenu: _openMenu))
        else if (openedSection != null)
          Expanded(
              child: DashboardSection(
                  key: ValueKey(openedSection),
                  titleKey: openedSection,
                  onMenu: _openMenu))
        else
          Expanded(
              child: IndexedStack(index: selectedTab, children: [
            PayoutsScreen(
                onMenu: _openMenu,
                onStatus: () => _openSection('status'),
                onBalance: () => _selectTab(1),
                active: selectedTab == 0 && !menuOpen),
            visitedTabs.contains(1)
                ? BalanceScreen(onMenu: _openMenu)
                : const SizedBox.shrink(),
            visitedTabs.contains(2)
                ? ShopScreen(onMenu: _openMenu)
                : const SizedBox.shrink(),
            visitedTabs.contains(3)
                ? TreeScreen(onMenu: _openMenu)
                : const SizedBox.shrink(),
            visitedTabs.contains(ForeverBottomBar.cartIndex)
                ? ServerCartScreen(key: ValueKey(_cartVisit), onMenu: _openMenu)
                : const SizedBox.shrink(),
          ])),
      ]);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final drawerWidth = (width * .86).clamp(0.0, 390.0).toDouble();
    return AppNavigation(
      onNotifications: () => _openSection('notifications'),
      child: Scaffold(
        backgroundColor: C.bg,
        body: SafeArea(
          bottom: false,
          child: Stack(children: [
            Positioned.fill(
              child: NavigatorPopHandler<Object?>(
                onPopWithResult: (result) =>
                    _navigator.currentState?.pop(result),
                child: Navigator(
                  key: _navigator,
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => ListenableBuilder(
                      listenable: Listenable.merge([_selection, _menuOpen]),
                      builder: (context, child) =>
                          _content(_selection.value.$1, _selection.value.$2),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !menuOpen,
                child: AnimatedOpacity(
                  opacity: menuOpen ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: GestureDetector(
                    onTap: _closeMenu,
                    child: const ColoredBox(color: Color(0x77000000)),
                  ),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              top: 0,
              bottom: 0,
              left: menuOpen ? 0.0 : -drawerWidth - 2.0,
              width: drawerWidth,
              child: Material(
                  color: Colors.white,
                  child:
                      ForeverDrawer(onClose: _closeMenu, onOpen: _openSection)),
            ),
          ]),
        ),
        bottomNavigationBar: ForeverBottomBar(
            selectedIndex: _selection.value.$1, onSelect: _selectTab),
      ),
    );
  }
}
