import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'api_screens.dart';
import '../core/app_state.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/ui.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  @override
  Widget build(BuildContext context) => NavigatorPopHandler(
      onPopWithResult: (_) => _navigatorKey.currentState!.maybePop(),
      child: Navigator(
        key: _navigatorKey,
        onGenerateRoute: (_) => CupertinoPageRoute<void>(
          builder: (_) => ShopLanding(onMenu: widget.onMenu),
        ),
      ));
}

void toCart(BuildContext context, VoidCallback onMenu) {
  Navigator.of(context).push(CupertinoPageRoute<void>(
      builder: (_) => ServerCartScreen(onMenu: onMenu)));
}

/// Reusable top-bar and scrolling content container used on all shop routes.
class _ShopLayout extends StatelessWidget {
  const _ShopLayout({required this.onMenu, required this.children});
  final VoidCallback onMenu;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Material(
      key: const ValueKey('shop-page-surface'),
      color: C.bg,
      child: SizedBox.expand(
          child: Column(children: [
        AppTopBar(onMenu: onMenu),
        Expanded(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                children: children)),
      ])));
}

class _ShopBreadcrumb extends StatelessWidget {
  const _ShopBreadcrumb({required this.labelKey, required this.onCart});
  final String labelKey;
  final VoidCallback onCart;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: BackLabel(labelKey: labelKey)),
        CartAction(onTap: onCart),
      ]);
}

class ShopLanding extends StatefulWidget {
  const ShopLanding({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  State<ShopLanding> createState() => _ShopLandingState();
}

class _ShopLandingState extends State<ShopLanding> {
  Future<List<CatalogCategory>>? _categories;
  Future<List<Program>>? _programs;
  AppLanguage? _loadedLanguage;
  final TextEditingController _search = TextEditingController();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppScope.watch(context);
    if (_loadedLanguage == state.language && _categories != null) return;
    _loadedLanguage = state.language;
    final api = state.api;
    _categories = api.getCategories();
    _programs = api.getPrograms();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ShopLayout(onMenu: widget.onMenu, children: [
        ScreenTitle(tr(context, 'shop'),
            trailing: CartAction(onTap: () => toCart(context, widget.onMenu))),
        const SizedBox(height: 8),
        Text(tr(context, 'activityPrograms'),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 9),
        FutureBuilder<List<Program>>(
            future: _programs,
            builder: (context, snap) => snap.hasData
                ? Row(children: [
                    for (final program in snap.data!) ...[
                      Expanded(child: _landingProgramCard(context, program)),
                      if (program != snap.data!.last) const SizedBox(width: 9),
                    ],
                  ])
                : snap.hasError
                    ? RetryNotice(
                        error: snap.error!,
                        onRetry: () => setState(() {
                              _programs =
                                  AppScope.watch(context).api.getPrograms();
                            }))
                    : const SizedBox(
                        height: 210,
                        child: Center(child: CircularProgressIndicator()))),
        const SizedBox(height: 10),
        Text(tr(context, 'programsSeparate'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: C.muted, fontSize: 12)),
        const SizedBox(height: 22),
        Text(tr(context, 'productCategories'),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: C.muted),
              hintText: tr(context, 'productSearch')),
          onSubmitted: (query) =>
              Navigator.of(context).push(CupertinoPageRoute<void>(
            builder: (_) =>
                CategoryScreen(onMenu: widget.onMenu, initialSearch: query),
          )),
        ),
        const SizedBox(height: 11),
        FutureBuilder<List<CatalogCategory>>(
            future: _categories,
            builder: (context, snap) => snap.hasData
                ? GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 9,
                      mainAxisSpacing: 9,
                      childAspectRatio: 1.70,
                    ),
                    itemCount: snap.data!.length,
                    itemBuilder: (context, index) {
                      final category = snap.data![index];
                      return InkWell(
                        onTap: () =>
                            Navigator.of(context).push(CupertinoPageRoute<void>(
                          builder: (_) => CategoryScreen(
                              onMenu: widget.onMenu, category: category),
                        )),
                        child: Stack(children: [
                          Positioned.fill(
                              child: ProductPicture(
                                  filename: category.image, radius: 13)),
                          Positioned.fill(
                              child: Container(
                                  decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFF5EAF5),
                                Color(0xEBF5EAF5),
                                Color(0x00F5EAF5)
                              ],
                              stops: [0, .47, .83],
                            ),
                          ))),
                          Positioned(
                              left: 10,
                              top: 10,
                              right: 5,
                              child: Text(tr(context, category.titleKey),
                                  maxLines: 2,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black))),
                        ]),
                      );
                    },
                  )
                : snap.hasError
                    ? RetryNotice(
                        error: snap.error!,
                        onRetry: () => setState(() {
                              _categories =
                                  AppScope.watch(context).api.getCategories();
                            }))
                    : const SizedBox(
                        height: 220,
                        child: Center(child: CircularProgressIndicator()))),
        const SizedBox(height: 16),
      ]);

  Widget _landingProgramCard(BuildContext context, Program program) {
    final dark = program.id == 'ELITE';
    final headingColor = dark ? const Color(0xFFF4D67B) : C.purpleDark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
            color: dark ? const Color(0xFF8F57AA) : const Color(0xFFD7B8EF)),
        gradient: dark
            ? const LinearGradient(
                colors: [Color(0xFF693079), Color(0xFF8441A4)],
              )
            : const LinearGradient(colors: [Colors.white, Color(0xFFFCF7FF)]),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(program.id,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: headingColor)),
        const SizedBox(height: 5),
        Text('${formatMoney(program.pv)} Б',
            style: TextStyle(
                fontSize: 30,
                height: 1,
                fontWeight: FontWeight.w800,
                color: dark ? Colors.white : C.purpleDark)),
        const SizedBox(height: 13),
        Row(children: [
          Icon(Icons.calendar_month_outlined,
              color: dark ? Colors.white : C.purple, size: 19),
          const SizedBox(width: 5),
          Expanded(
              child: Text('${program.months} ${tr(context, 'monthsActivity')}',
                  style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      color: dark ? Colors.white : C.ink))),
        ]),
        const SizedBox(height: 15),
        PrimaryButton(
          label: tr(context, program.id == 'PRO' ? 'selectPro' : 'selectElite'),
          height: 37,
          inverse: dark,
          onTap: () => Navigator.of(context).push(CupertinoPageRoute<void>(
            builder: (_) =>
                ProgramScreen(onMenu: widget.onMenu, program: program),
          )),
        ),
      ]),
    );
  }
}

class CategoryScreen extends StatefulWidget {
  const CategoryScreen(
      {super.key, required this.onMenu, this.category, this.initialSearch});
  final VoidCallback onMenu;
  final CatalogCategory? category;
  final String? initialSearch;
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late final TextEditingController _search;
  Future<List<Product>>? _products;
  AppLanguage? _loadedLanguage;
  Timer? _searchDebounce;
  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialSearch ?? '');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = AppScope.watch(context).language;
    if (_products == null || _loadedLanguage != language) {
      _loadedLanguage = language;
      _products = _query();
    }
  }

  Future<List<Product>> _query() => AppScope.watch(context)
      .api
      .getProducts(categoryId: widget.category?.id, search: _search.text);
  void _refresh() => setState(() {
        _products = _query();
      });
  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ShopLayout(onMenu: widget.onMenu, children: [
        _ShopBreadcrumb(
            labelKey: 'backToShop',
            onCart: () => toCart(context, widget.onMenu)),
        Row(children: [
          Expanded(
              child: Text(
                  tr(context, widget.category?.titleKey ?? 'productCategories'),
                  style: Theme.of(context).textTheme.headlineLarge)),
        ]),
        const SizedBox(height: 7),
        Align(alignment: Alignment.centerRight, child: _countryChip(context)),
        const SizedBox(height: 9),
        Row(children: [
          Expanded(
              child: TextField(
            controller: _search,
            onChanged: (_) {
              _searchDebounce?.cancel();
              _searchDebounce =
                  Timer(const Duration(milliseconds: 350), _refresh);
            },
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: tr(
                    context,
                    widget.category?.id == 'perfumery'
                        ? 'findScent'
                        : 'productSearch')),
          )),
        ]),
        const SizedBox(height: 10),
        FutureBuilder<List<Product>>(
            future: _products,
            builder: (context, snap) {
              if (snap.hasError) {
                return RetryNotice(error: snap.error!, onRetry: _refresh);
              }
              if (!snap.hasData) {
                return const Center(
                    child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator()));
              }
              if (snap.data!.isEmpty) {
                return WhiteCard(
                    child: Center(child: Text(tr(context, 'noData'))));
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: .72,
                ),
                itemCount: snap.data!.length,
                itemBuilder: (context, i) => _productCard(snap.data![i]),
              );
            }),
        const SizedBox(height: 8),
      ]);

  Widget _productCard(Product product) => InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => Navigator.of(context).push(CupertinoPageRoute<void>(
          builder: (_) =>
              ProductScreen(onMenu: widget.onMenu, product: product),
        )),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: whiteCard(radius: 14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: ProductPicture(filename: product.image, radius: 9)),
            const SizedBox(height: 5),
            Text(product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 15, height: 1, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(product.volume,
                style: const TextStyle(color: C.muted, fontSize: 11)),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                          '${formatMoney(product.price)} ${AppScope.watch(context).currency}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)))),
              InfoBadge('${formatMoney(product.pv)} Б'),
            ]),
            const SizedBox(height: 5),
            PrimaryButton(
                label: tr(context, 'addToCart'),
                icon: Icons.shopping_bag_outlined,
                height: 34,
                onTap: product.available ? () => _addItem(product) : null),
          ]),
        ),
      );

  Future<void> _addItem(Product product) async {
    try {
      await AppScope.watch(context).addToCart(product);
      if (mounted) showNotice(context, message: tr(context, 'addedToCart'));
    } catch (error) {
      if (mounted) showNotice(context, message: error.toString());
    }
  }
}

Widget _countryChip(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
          border: Border.all(color: C.border),
          borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(AppScope.watch(context).currency == 'KZT' ? '🇰🇿' : '🇺🇿',
            style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 7),
        Text(
            AppScope.watch(context).currency == 'KZT'
                ? 'Қазақстан'
                : 'O‘zbekiston',
            style: const TextStyle(fontSize: 12)),
      ]),
    );

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key, required this.onMenu, required this.product});
  final VoidCallback onMenu;
  final Product product;
  @override
  Widget build(BuildContext context) =>
      ServerProductScreen(onMenu: onMenu, product: product);
}

class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key, required this.onMenu, required this.program});
  final VoidCallback onMenu;
  final Program program;
  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
  Future<List<ProgramVariant>>? _variants;
  AppLanguage? _loadedLanguage;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppScope.watch(context);
    if (_loadedLanguage == state.language && _variants != null) return;
    _loadedLanguage = state.language;
    _variants = state.api.getProgramVariants(widget.program.id);
  }

  @override
  Widget build(BuildContext context) =>
      _ShopLayout(onMenu: widget.onMenu, children: [
        _ShopBreadcrumb(
            labelKey: 'backToShop',
            onCart: () => toCart(context, widget.onMenu)),
        ScreenTitle('${tr(context, 'programTitle')} ${widget.program.id}'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD8BBF4)),
            borderRadius: BorderRadius.circular(13),
            color: C.lavender,
          ),
          child: Row(children: [
            Text('${formatMoney(widget.program.pv)} Б',
                style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: C.purpleDark)),
            const SizedBox(width: 14),
            Container(width: 1, height: 32, color: const Color(0xFFCDB5E5)),
            const SizedBox(width: 13),
            const Icon(Icons.calendar_month_outlined, color: C.purple),
            const SizedBox(width: 8),
            Expanded(
                child: Text(
                    '${widget.program.months} ${tr(context, 'monthsActivity')}',
                    style: const TextStyle(fontSize: 13))),
          ]),
        ),
        const SizedBox(height: 19),
        if (widget.program.code == 'elite' &&
            widget.program.slug.isNotEmpty) ...[
          PrimaryButton(
              label: tr(context, 'commerce.upgrade'),
              onTap: () => Navigator.of(context).push(CupertinoPageRoute<void>(
                  builder: (_) => ServerUpgradesScreen(
                      packageSlug: widget.program.slug,
                      onMenu: widget.onMenu)))),
          const SizedBox(height: 12),
        ],
        Text(tr(context, 'chooseSet'),
            style: Theme.of(context).textTheme.titleLarge),
        Text('${tr(context, 'eachSet')} — ${formatMoney(widget.program.pv)} Б',
            style: const TextStyle(color: C.muted)),
        const SizedBox(height: 10),
        FutureBuilder<List<ProgramVariant>>(
            future: _variants,
            builder: (context, snap) {
              if (snap.hasError) {
                return RetryNotice(
                    error: snap.error!,
                    onRetry: () => setState(() {
                          _variants = AppScope.watch(context)
                              .api
                              .getProgramVariants(widget.program.id);
                        }));
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 9,
                  childAspectRatio: .75,
                ),
                itemCount: snap.data!.length,
                itemBuilder: (context, i) {
                  final variant = snap.data![i];
                  return Container(
                    padding: const EdgeInsets.all(5),
                    decoration: whiteCard(radius: 14),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                              child: ProductPicture(
                                  filename: variant.image, radius: 9)),
                          const SizedBox(height: 6),
                          SizedBox(
                              height: 39,
                              child: Text(tr(context, variant.titleKey),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.15,
                                      fontWeight: FontWeight.w700))),
                          Row(children: [
                            Expanded(
                                child: Text(
                                    '${formatMoney(widget.program.pv)} Б',
                                    style: const TextStyle(
                                        color: C.purple,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800))),
                            SizedBox(
                                width: 82,
                                child: PrimaryButton(
                                    label: tr(context, 'select'),
                                    height: 33,
                                    onTap: () => Navigator.of(context)
                                            .push(CupertinoPageRoute<void>(
                                          builder: (_) => ProgramVariantScreen(
                                              onMenu: widget.onMenu,
                                              program: widget.program,
                                              variant: variant),
                                        )))),
                          ]),
                        ]),
                  );
                },
              );
            }),
      ]);
}

class ProgramVariantScreen extends StatelessWidget {
  const ProgramVariantScreen(
      {super.key,
      required this.onMenu,
      required this.program,
      required this.variant});
  final VoidCallback onMenu;
  final Program program;
  final ProgramVariant variant;
  @override
  Widget build(BuildContext context) => ServerProgramVariantScreen(
      onMenu: onMenu, program: program, variant: variant);
}
