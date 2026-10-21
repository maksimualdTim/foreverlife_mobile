import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/app_state.dart';
import '../core/l10n.dart';
import '../core/theme.dart';

String productImage(String filename) => 'assets/images/products/$filename';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.width = 148});
  final double width;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/images/logo.svg',
        width: width,
        fit: BoxFit.contain,
        semanticsLabel: 'Forever Life',
      );
}

class SvgIcon extends StatelessWidget {
  const SvgIcon(this.name, {super.key, this.size = 25, this.color = C.ink});
  final String name;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/icons/$name.svg',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
}

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    return PopupMenuButton<AppLanguage>(
      tooltip: tr(context, 'language'),
      initialValue: state.language,
      onSelected: state.setLanguage,
      itemBuilder: (_) => [
        for (final language in AppLanguage.values)
          CheckedPopupMenuItem(
            value: language,
            checked: language == state.language,
            child: Text(language.name.toUpperCase()),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(state.language.name.toUpperCase(),
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: C.purple)),
          const Icon(Icons.expand_more, size: 18, color: C.purple),
        ]),
      ),
    );
  }
}

class AppNavigation extends InheritedWidget {
  const AppNavigation(
      {super.key, required this.onNotifications, required super.child});
  final VoidCallback onNotifications;
  static AppNavigation? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppNavigation>();
  @override
  bool updateShouldNotify(AppNavigation oldWidget) =>
      onNotifications != oldWidget.onNotifications;
}

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, required this.onMenu, this.showLanguage = true});
  final VoidCallback onMenu;
  final bool showLanguage;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final navigation = AppNavigation.maybeOf(context);
    return SizedBox(
      height: 65,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          IconButton(
            tooltip: tr(context, 'menu'),
            onPressed: onMenu,
            icon: const Icon(Icons.menu, color: Color(0xFF54516E), size: 29),
          ),
          const Expanded(child: Center(child: BrandMark(width: 138))),
          if (navigation != null)
            IconButton(
              tooltip: tr(context, 'notifications'),
              onPressed: () {
                state.refreshNotificationCount();
                navigation.onNotifications();
              },
              icon: Badge(
                key: const ValueKey('notification-badge'),
                isLabelVisible: state.unreadNotifications > 0,
                label: Text(state.unreadNotifications > 99
                    ? '99+'
                    : '${state.unreadNotifications}'),
                child:
                    const Icon(Icons.notifications_outlined, color: C.purple),
              ),
            ),
          if (showLanguage) const LanguagePicker(compact: true),
        ]),
      ),
    );
  }
}

class BackLabel extends StatelessWidget {
  const BackLabel({super.key, required this.labelKey, this.onTap});
  final String labelKey;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.arrow_back_ios_new, size: 15, color: C.purple),
            const SizedBox(width: 5),
            Text(tr(context, labelKey),
                style: const TextStyle(color: C.purple, fontSize: 13)),
          ]),
        ),
      );
}

class CartAction extends StatelessWidget {
  const CartAction({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final count = AppScope.watch(context).cartCount;
    return IconButton(
      onPressed: onTap,
      tooltip: tr(context, 'cart'),
      icon: Stack(clipBehavior: Clip.none, children: [
        const Icon(Icons.shopping_cart_outlined,
            size: 31, color: Color(0xFF565078)),
        if (count > 0)
          Positioned(
            right: -4,
            top: -7,
            child: Container(
              decoration:
                  const BoxDecoration(color: C.purple, shape: BoxShape.circle),
              constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
              alignment: Alignment.center,
              child: Text('$count',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ),
          ),
      ]),
    );
  }
}

class WhiteCard extends StatelessWidget {
  const WhiteCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14),
      this.margin,
      this.radius = 17});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: whiteCard(radius: radius),
        child: Material(type: MaterialType.transparency, child: child),
      );
}

class ProductPicture extends StatelessWidget {
  const ProductPicture(
      {super.key,
      required this.filename,
      this.height,
      this.fit = BoxFit.cover,
      this.radius = 12});
  final String filename;
  final double? height, radius;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? 12),
        child: filename.startsWith('http') || filename.startsWith('/')
            ? Image.network(
                filename.startsWith('http')
                    ? filename
                    : Uri.parse(const String.fromEnvironment('API_BASE_URL',
                            defaultValue: 'http://127.0.0.1:8000'))
                        .resolve(filename)
                        .toString(),
                height: height,
                width: double.infinity,
                fit: fit,
                errorBuilder: _imageError)
            : Image.asset(productImage(filename),
                height: height,
                width: double.infinity,
                fit: fit,
                errorBuilder: _imageError),
      );
  Widget _imageError(BuildContext context, Object error, StackTrace? stack) =>
      Container(
          height: height ?? 130,
          color: C.lavender,
          alignment: Alignment.center,
          child: const Icon(Icons.image_outlined, color: C.muted));
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
      {super.key,
      required this.label,
      required this.onTap,
      this.icon,
      this.inverse = false,
      this.height = 46});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool inverse;
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: inverse ? null : C.gradient,
            color: inverse ? Colors.white : null,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(13),
                child: Center(
                    child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon,
                          color: inverse ? C.purple : Colors.white, size: 20),
                      const SizedBox(width: 7)
                    ],
                    Flexible(
                        child: Text(label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: inverse ? C.purple : Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700))),
                  ],
                )),
              )),
        ),
      );
}

void showNotice(BuildContext context, {String? message}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    duration: const Duration(seconds: 2),
    content: Text(message ?? tr(context, 'saved')),
  ));
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
              child: Text(title,
                  style: Theme.of(context).textTheme.headlineLarge)),
          if (trailing != null) trailing!,
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child:
                Text(title, style: Theme.of(context).textTheme.headlineMedium)),
        if (trailing != null) trailing!,
      ]);
}

class RetryNotice extends StatelessWidget {
  const RetryNotice({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(error.toString(), textAlign: TextAlign.center),
        TextButton(onPressed: onRetry, child: Text(tr(context, 'retry'))),
      ]));
}

class InfoBadge extends StatelessWidget {
  const InfoBadge(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
        decoration: BoxDecoration(
            color: C.lavender, borderRadius: BorderRadius.circular(30)),
        child: Text(text,
            style: const TextStyle(
                color: C.purpleDark,
                fontWeight: FontWeight.w800,
                fontSize: 14)),
      );
}
