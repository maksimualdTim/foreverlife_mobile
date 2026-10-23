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

/// RU / UZ / KZ dropdown matching the web `LanguageSwitch`: a rounded pill
/// (globe · code · chevron) opening a card with code, native name and a check.
class LanguagePicker extends StatefulWidget {
  const LanguagePicker({super.key, this.compact = false});
  final bool compact;
  @override
  State<LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends State<LanguagePicker> {
  static const _titles = {
    AppLanguage.ru: 'Русский',
    AppLanguage.uz: 'O‘zbekcha',
    AppLanguage.kz: 'Қазақша',
  };
  static const _menuWidth = 184.0;
  final _controller = MenuController();
  bool _open = false;

  // Opens under the pill with right edges aligned, like the web's
  // `placement="bottom end"`.
  void _toggle(BuildContext anchor) {
    if (_controller.isOpen) return _controller.close();
    final size = (anchor.findRenderObject() as RenderBox).size;
    _controller.open(
        position: Offset(size.width - _menuWidth, size.height + 6));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final compact = widget.compact;
    return MenuAnchor(
      controller: _controller,
      onOpen: () => setState(() => _open = true),
      onClose: () => setState(() => _open = false),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: WidgetStatePropertyAll(C.ink.withValues(alpha: 0.35)),
        elevation: const WidgetStatePropertyAll(8),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
        fixedSize: const WidgetStatePropertyAll(Size.fromWidth(_menuWidth)),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: C.border),
        )),
      ),
      menuChildren: [
        for (final language in AppLanguage.values)
          MenuItemButton(
            onPressed: () => state.setLanguage(language),
            style: ButtonStyle(
              padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 10)),
              minimumSize:
                  const WidgetStatePropertyAll(Size(_menuWidth - 12, 44)),
              shape: const WidgetStatePropertyAll(RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)))),
              overlayColor: const WidgetStatePropertyAll(C.lavenderSoft),
              backgroundColor: WidgetStateProperty.resolveWith((states) =>
                  states.contains(WidgetState.focused) ||
                          states.contains(WidgetState.hovered)
                      ? C.lavenderSoft
                      : Colors.transparent),
            ),
            trailingIcon: language == state.language
                ? const SvgIcon('check', size: 16, color: C.purple)
                : const SizedBox(width: 16),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: 28,
                child: Text(language.name.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: C.muted)),
              ),
              Text(_titles[language]!,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, color: C.ink)),
              const SizedBox(width: 12),
            ]),
          ),
      ],
      builder: (context, controller, _) => Semantics(
        button: true,
        label: tr(context, 'language'),
        child: Material(
          color: _open ? C.lavender : Colors.white,
          shape: const StadiumBorder(side: BorderSide(color: C.border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _toggle(context),
            hoverColor: C.lavenderSoft,
            splashColor: C.lavender,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: compact ? 36 : 44),
              child: Padding(
                padding: EdgeInsets.only(
                    left: compact ? 10 : 14, right: compact ? 8 : 12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  SvgIcon('globe', size: compact ? 16 : 18, color: C.muted),
                  const SizedBox(width: 6),
                  Text(state.language.name.toUpperCase(),
                      style: TextStyle(
                          fontSize: compact ? 13 : 15,
                          fontWeight: FontWeight.w700,
                          color: C.ink)),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: SvgIcon('chevron-down',
                        size: compact ? 15 : 17, color: C.muted),
                  ),
                ]),
              ),
            ),
          ),
        ),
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
        // Burger and bell left · logo centred · language right, as on web.
        child: Row(children: [
          Expanded(
            child: Row(children: [
              IconButton(
                tooltip: tr(context, 'menu'),
                onPressed: onMenu,
                icon:
                    const Icon(Icons.menu, color: Color(0xFF54516E), size: 29),
              ),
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
                    child: const SvgIcon('bell', size: 22),
                  ),
                ),
            ]),
          ),
          const BrandMark(width: 138),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: showLanguage
                  ? const LanguagePicker(compact: true)
                  : const SizedBox.shrink(),
            ),
          ),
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
  const ScreenTitle(this.title, {super.key, this.trailing, this.subtitle});
  final String title;
  final Widget? trailing;

  /// Muted line under the title (web `PageTitle` subtitle).
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: subtitle == null ? 12 : 20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title, style: Theme.of(context).textTheme.headlineLarge),
                if (subtitle != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(subtitle!,
                          style:
                              const TextStyle(fontSize: 16, color: C.muted))),
              ])),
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
