import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import 'ui.dart';

class ForeverBottomBar extends StatelessWidget {
  const ForeverBottomBar(
      {super.key, required this.selectedIndex, required this.onSelect});
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  static const labels = ['payouts', 'balance', 'shop', 'tree', 'settings'];
  static const iconNames = ['payouts', 'wallet', 'shop', 'tree', 'settings'];

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: C.border.withAlpha(204))),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: const EdgeInsets.only(top: 6, bottom: 2),
          child: Row(children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                  child: InkWell(
                onTap: () => onSelect(i),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  SvgIcon(iconNames[i],
                      size: 24,
                      color: selectedIndex == i
                          ? C.purple
                          : const Color(0xFF55516D)),
                  const SizedBox(height: 4),
                  FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(tr(context, labels[i]),
                          style: TextStyle(
                              fontSize: 11,
                              color: selectedIndex == i ? C.purple : C.ink))),
                  const SizedBox(height: 5),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 2.5,
                    width: 39,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: selectedIndex == i ? C.purple : Colors.transparent,
                    ),
                  ),
                ]),
              )),
          ]),
        ),
      );
}
