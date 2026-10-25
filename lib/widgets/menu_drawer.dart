import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import 'ui.dart';

class ForeverDrawer extends StatelessWidget {
  const ForeverDrawer({super.key, required this.onClose, required this.onOpen});
  final VoidCallback onClose;
  final ValueChanged<String> onOpen;

  static const items = <(String, IconData)>[
    ('miti', Icons.school_outlined),
    ('status', Icons.person_outline),
    ('personalPartners', Icons.hub_outlined),
    ('orderHistory', Icons.receipt_long_outlined),
    ('settings', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        child: SafeArea(
          top: false,
          bottom: false,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                child: Row(children: [
                  const Expanded(child: BrandMark(width: 143)),
                  IconButton(
                      onPressed: onClose,
                      icon: const Icon(Icons.close, color: C.muted)),
                ])),
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: LanguagePicker()),
            Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: Text(tr(context, 'menu'),
                    style: Theme.of(context).textTheme.headlineLarge)),
            Expanded(
                child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: items.length,
              separatorBuilder: (_, i) =>
                  const Divider(height: 5, color: C.border),
              itemBuilder: (context, index) {
                final item = items[index];
                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                    onTap: () => onOpen(item.$1),
                    leading: Container(
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                          color: C.lavender,
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(item.$2, color: C.purple, size: 25),
                    ),
                    title: Text(tr(context, item.$1),
                        style: const TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w500)),
                    trailing: const Icon(Icons.chevron_right,
                        color: C.muted, size: 22),
                  ),
                );
              },
            )),
            SafeArea(
              top: false,
              child: ListTile(
                leading: const Icon(Icons.logout, color: C.purple),
                title: Text(tr(context, 'logout')),
                onTap: () async {
                  onClose();
                  try {
                    await AppScope.watch(context).logout();
                  } catch (error) {
                    if (context.mounted) {
                      showNotice(context, message: error.toString());
                    }
                  }
                },
              ),
            ),
          ]),
        ),
      );
}
