import 'dart:async';

import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import 'lucide.dart';

/// Port of the web `TreeToolbar`: "My tree" reset, Tree/List switch and the
/// partner search with its floating results card.
const _canvas = Color(0xFFF8F8FC);
const _subtle = Color(0xFF9A9AAC);
const _primaryVivid = Color(0xFF7E12F6);
const _searchDebounce = Duration(milliseconds: 350);
const _minSearchLength = 2;

enum TreeViewMode { tree, list }

class TreeToolbar extends StatefulWidget {
  const TreeToolbar({
    super.key,
    required this.search,
    required this.onSelectPartner,
    required this.onReset,
    required this.isViewingOwnTree,
    required this.viewMode,
    required this.onViewModeChange,
    this.initialQuery = '',
  });
  final Future<List<JsonMap>> Function(String) search;
  final ValueChanged<JsonMap> onSelectPartner;
  final VoidCallback onReset;
  final bool isViewingOwnTree;
  final TreeViewMode viewMode;
  final ValueChanged<TreeViewMode> onViewModeChange;
  final String initialQuery;

  @override
  State<TreeToolbar> createState() => _TreeToolbarState();
}

class _TreeToolbarState extends State<TreeToolbar> {
  late final _text = TextEditingController(text: widget.initialQuery);
  final _focus = FocusNode();
  final _overlay = OverlayPortalController();
  final _link = LayerLink();
  Timer? _debounce;
  int _generation = 0;
  List<JsonMap> _results = [];
  bool _searching = false, _open = false;

  String get _query => _text.text.trim();
  bool get _canSearch => _query.length >= _minSearchLength;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) _setOpen(true);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _setOpen(bool open) {
    setState(() => _open = open);
    if (open && _canSearch) {
      _overlay.show();
    } else {
      _overlay.hide();
    }
  }

  void _changed(String _) {
    _debounce?.cancel();
    final generation = ++_generation;
    setState(() {
      _searching = _canSearch;
      _results = [];
    });
    _setOpen(true);
    if (!_canSearch) return;
    final query = _query;
    _debounce = Timer(_searchDebounce, () async {
      try {
        final results = await widget.search(query);
        if (!mounted || generation != _generation) return;
        setState(() => _results = results);
      } catch (_) {
        if (!mounted || generation != _generation) return;
        setState(() => _results = []);
      } finally {
        if (mounted && generation == _generation) {
          setState(() => _searching = false);
        }
      }
    });
  }

  void _clear() {
    _debounce?.cancel();
    _generation++;
    _text.clear();
    setState(() {
      _results = [];
      _searching = false;
    });
    _setOpen(false);
  }

  void _select(JsonMap partner) {
    _text.text =
        '${partner['firstName'] ?? ''} ${partner['lastName'] ?? ''}'.trim();
    _focus.unfocus();
    _setOpen(false);
    widget.onSelectPartner(partner);
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
            color: C.surface,
            border: Border(bottom: BorderSide(color: C.border))),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(children: [
          Row(children: [
            _resetButton(context),
            const Spacer(),
            _viewModes(context),
          ]),
          const SizedBox(height: 10),
          _searchField(context),
        ]),
      );

  Widget _resetButton(BuildContext context) => Opacity(
        opacity: widget.isViewingOwnTree ? .5 : 1,
        child: Tooltip(
          message: tr(context, 'office.tree.myTree'),
          child: Material(
            color: C.surface,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: C.border)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.isViewingOwnTree
                  ? null
                  : () {
                      _clear();
                      widget.onReset();
                    },
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Center(
                    child: LucideIcon(Lucide.rotateCcw,
                        size: 18, strokeWidth: 1.75, color: C.ink)),
              ),
            ),
          ),
        ),
      );

  Widget _viewModes(BuildContext context) {
    Widget mode(TreeViewMode value, String icon, String label) {
      final active = widget.viewMode == value;
      final color = active ? Colors.white : C.muted;
      return Semantics(
        button: true,
        selected: active,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onViewModeChange(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
                color: active ? _primaryVivid : Colors.transparent,
                borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
              LucideIcon(icon, size: 17, strokeWidth: 1.75, color: color),
              Text(tr(context, label),
                  style: TextStyle(
                      color: color, fontSize: 15, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      );
    }

    return Semantics(
      label: tr(context, 'cabinet.tree.viewMode'),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: C.border)),
        child: Row(mainAxisSize: MainAxisSize.min, spacing: 2, children: [
          mode(TreeViewMode.tree, Lucide.network, 'cabinet.tree.treeView'),
          mode(TreeViewMode.list, Lucide.listTree, 'cabinet.tree.listView'),
        ]),
      ),
    );
  }

  Widget _searchField(BuildContext context) => TapRegion(
        groupId: _link,
        onTapOutside: (_) {
          if (_open) {
            _focus.unfocus();
            _setOpen(false);
          }
        },
        child: CompositedTransformTarget(
          link: _link,
          child: OverlayPortal(
            controller: _overlay,
            overlayChildBuilder: (context) => CompositedTransformFollower(
              link: _link,
              targetAnchor: Alignment.bottomLeft,
              offset: const Offset(0, 8),
              child: Align(
                alignment: Alignment.topLeft,
                child: TapRegion(
                  groupId: _link,
                  child: SizedBox(
                    width: _link.leaderSize?.width,
                    child: _resultsCard(context),
                  ),
                ),
              ),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _open ? C.surface : _canvas,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _open ? C.purple : C.border),
                boxShadow: _open
                    ? [
                        BoxShadow(
                            color: C.purple.withValues(alpha: .15),
                            spreadRadius: 2)
                      ]
                    : null,
              ),
              child: Row(spacing: 8, children: [
                const LucideIcon(Lucide.search,
                    size: 20, strokeWidth: 1.75, color: C.muted),
                Expanded(
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    onChanged: _changed,
                    autocorrect: false,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(fontSize: 16, color: C.ink),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      // Clipped, not ellipsized, like the web input.
                      hint: Text(tr(context, 'office.tree.search'),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: const TextStyle(fontSize: 16, color: _subtle)),
                    ),
                  ),
                ),
                if (_searching)
                  const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: C.purple,
                          backgroundColor: C.border))
                else if (_text.text.isNotEmpty)
                  Transform.translate(
                    offset: const Offset(8, 0),
                    child: Tooltip(
                      message: tr(context, 'ui.clearSearch'),
                      child: InkResponse(
                        onTap: _clear,
                        radius: 18,
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Center(
                              child: LucideIcon(Lucide.x,
                                  size: 16, strokeWidth: 1.75, color: C.muted)),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      );

  Widget _resultsCard(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x1A10101C),
                  blurRadius: 32,
                  offset: Offset(0, 8))
            ]),
        child: Material(
          color: C.surface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: C.border)),
          clipBehavior: Clip.antiAlias,
          child: _searching
              ? Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Text(tr(context, 'ui.searchingPartners'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, color: C.muted)),
                )
              : _results.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 20),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(tr(context, 'ui.noPartners'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: C.ink)),
                        const SizedBox(height: 4),
                        Text(
                            tr(context, 'office.tree.searchEmpty')
                                .replaceAll('{{query}}', _query),
                            textAlign: TextAlign.center,
                            style:
                                const TextStyle(fontSize: 14, color: C.muted)),
                      ]),
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: ListView(
                        padding: const EdgeInsets.all(6),
                        shrinkWrap: true,
                        children: [
                          for (final partner in _results)
                            _ResultItem(
                                partner: partner,
                                onTap: () => _select(partner)),
                        ],
                      ),
                    ),
        ),
      );
}

class _ResultItem extends StatelessWidget {
  const _ResultItem({required this.partner, required this.onTap});
  final JsonMap partner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final first = '${partner['firstName'] ?? ''}';
    final last = '${partner['lastName'] ?? ''}';
    final initials = '${first.isEmpty ? '' : first[0]}'
            '${last.isEmpty ? '' : last[0]}'
        .toUpperCase();
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: C.lavenderSoft,
        highlightColor: C.lavenderSoft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(spacing: 12, children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: C.lavender, shape: BoxShape.circle),
                child: initials.isEmpty
                    ? const LucideIcon(Lucide.userRound,
                        size: 17, strokeWidth: 1.8, color: C.purple)
                    : Text(initials,
                        style: const TextStyle(
                            color: C.purple,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
              ),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$first $last'.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: C.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('ID: ${partner['publicId']}',
                          style: const TextStyle(color: C.muted, fontSize: 14)),
                    ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
