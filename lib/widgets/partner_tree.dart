import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import 'lucide.dart';
import 'status_view.dart';
import 'tree_toolbar.dart';
import 'ui.dart';

/// Binary tree canvas mirroring the web `TreeCanvas` (react-d3-tree):
/// same tidy layout, node size, separation, straight connectors and node art.
const _nodeSize = Size(380, 250);
const _siblingSeparation = 1.0;
const _nonSiblingSeparation = 1.15;
const _minScale = .35;
const _maxScale = 2.0;
const _initialRootY = 140.0;

const _primary = C.purple;
const _primaryDeep = C.purpleDark;
const _emerald = Color(0xFF059669);
const _gold = Color(0xFFE6A83F);
const _lineStrong = Color(0xFFE4D3F1);
const _canvas = Color(0xFFFBFBFD); // canvas/60 over the white panel

// Partner node box, relative to the avatar centre (web: hit rect -40,-47).
const _partnerOrigin = Offset(40, 47);
const _partnerBox = Size(270, 130);
// Empty slot box, relative to the add button centre (web: hit rect -38,-38).
const _emptyOrigin = Offset(38, 38);
const _emptyBox = Size(235, 76);

class PartnerTree extends StatefulWidget {
  const PartnerTree(
      {super.key,
      required this.root,
      required this.loadChildren,
      required this.onDetails,
      required this.onPlace,
      this.toolbar,
      this.viewMode = TreeViewMode.tree});
  final JsonMap root;

  /// Rendered inside the panel above the tree, like the web toolbar.
  final Widget? toolbar;
  final TreeViewMode viewMode;
  final Future<JsonMap> Function(String) loadChildren;
  final ValueChanged<JsonMap> onDetails;
  final void Function(String parentId, String side) onPlace;

  @override
  State<PartnerTree> createState() => _PartnerTreeState();
}

class _Partner {
  _Partner(this.data)
      : expanded = data['isExpanded'] == true,
        loaded = data['isExpanded'] == true {
    if (loaded) children = _slotsFrom(data);
  }

  JsonMap data;
  bool expanded;
  bool loaded;
  List<_Slot> children = [];

  String get id => data['publicId'] as String;

  List<_Slot> _slotsFrom(JsonMap json) {
    final raw = (json['children'] as List? ?? []).cast<JsonMap>();
    return [
      for (final side in ['left', 'right'])
        _Slot(
            id,
            side,
            switch (raw
                .where((child) => child['position'] == side)
                .firstOrNull?['node']) {
              final JsonMap node => _Partner(node),
              _ => null,
            }),
    ];
  }
}

class _Slot {
  _Slot(this.parentId, this.side, this.partner);
  final String parentId;
  final String side;
  final _Partner? partner;
}

/// Visible tree node used for layout (port of d3-hierarchy `tree`).
class _LayoutNode {
  _LayoutNode(this.partner, this.slot, this.parent, this.index, this.depth);
  final _Partner? partner;
  final _Slot? slot;
  final _LayoutNode? parent;
  final int index;
  final int depth;
  List<_LayoutNode> children = [];
  double x = 0, y = 0;

  // Buchheim–Walker working fields.
  late _LayoutNode a = this;
  _LayoutNode? ancestorA, t;
  double z = 0, m = 0, c = 0, s = 0;
}

class _PartnerTreeState extends State<PartnerTree> {
  late final _Partner _root = _Partner(widget.root);
  final _transform = TransformationController();
  final Set<String> _loading = {};
  double? _viewportWidth;

  @override
  void didUpdateWidget(PartnerTree old) {
    super.didUpdateWidget(old);
    // The web remounts the canvas when switching back, which re-centres it.
    if (old.viewMode != widget.viewMode) _viewportWidth = null;
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  _Partner? _find(_Partner node, String id) {
    if (node.id == id) return node;
    for (final slot in node.children) {
      final found = slot.partner == null ? null : _find(slot.partner!, id);
      if (found != null) return found;
    }
    return null;
  }

  Future<void> _toggle(String id) async {
    final node = _find(_root, id);
    if (node == null || _loading.contains(id)) return;
    if (node.expanded || node.loaded) {
      setState(() => node.expanded = !node.expanded);
      return;
    }
    if (node.data['leftBranchPublicId'] == null &&
        node.data['rightBranchPublicId'] == null) {
      setState(() {
        node
          ..expanded = true
          ..loaded = true
          ..children = [_Slot(id, 'left', null), _Slot(id, 'right', null)];
      });
      return;
    }
    setState(() => _loading.add(id));
    try {
      final loaded = await widget.loadChildren(id);
      if (!mounted) return;
      setState(() {
        node
          ..data = {...node.data, ...loaded}
          ..expanded = true
          ..loaded = true
          ..children = node._slotsFrom(loaded);
      });
    } catch (error) {
      if (mounted) showNotice(context, message: error.toString());
    } finally {
      if (mounted) setState(() => _loading.remove(id));
    }
  }

  // ---- Layout -------------------------------------------------------------

  _LayoutNode _buildLayout(_Partner partner, _LayoutNode? parent, int index,
      int depth, _Slot? slot) {
    final node = _LayoutNode(partner, slot, parent, index, depth);
    if (partner.expanded) {
      // Slots are already ordered left, right.
      for (final (i, child) in partner.children.indexed) {
        node.children.add(child.partner != null
            ? _buildLayout(child.partner!, node, i, depth + 1, child)
            : _LayoutNode(null, child, node, i, depth + 1));
      }
    }
    return node;
  }

  double _separation(_LayoutNode a, _LayoutNode b) =>
      identical(a.parent, b.parent)
          ? _siblingSeparation
          : _nonSiblingSeparation;

  _LayoutNode? _nextLeft(_LayoutNode v) =>
      v.children.isNotEmpty ? v.children.first : v.t;

  _LayoutNode? _nextRight(_LayoutNode v) =>
      v.children.isNotEmpty ? v.children.last : v.t;

  void _moveSubtree(_LayoutNode wm, _LayoutNode wp, double shift) {
    final change = shift / (wp.index - wm.index);
    wp.c -= change;
    wp.s += shift;
    wm.c += change;
    wp.z += shift;
    wp.m += shift;
  }

  void _executeShifts(_LayoutNode v) {
    var shift = 0.0, change = 0.0;
    for (final w in v.children.reversed) {
      w.z += shift;
      w.m += shift;
      change += w.c;
      shift += w.s + change;
    }
  }

  _LayoutNode _apportion(_LayoutNode v, _LayoutNode? w, _LayoutNode ancestor,
      List<_LayoutNode> siblings) {
    if (w == null) return ancestor;
    _LayoutNode? vip = v, vop = v, vim = w;
    _LayoutNode? vom = siblings.first;
    var sip = vip.m, sop = vop.m, sim = vim.m, som = vom.m;
    while (true) {
      vim = _nextRight(vim!);
      vip = _nextLeft(vip!);
      if (vim == null || vip == null) break;
      vom = _nextLeft(vom!);
      vop = _nextRight(vop!);
      vop!.a = v;
      final shift = vim.z + sim - vip.z - sip + _separation(vim, vip);
      if (shift > 0) {
        final a = identical(vim.a.parent, v.parent) ? vim.a : ancestor;
        _moveSubtree(a, v, shift);
        sip += shift;
        sop += shift;
      }
      sim += vim.m;
      sip += vip.m;
      som += vom!.m;
      sop += vop.m;
    }
    if (vim != null && _nextRight(vop!) == null) {
      vop.t = vim;
      vop.m += sim - sop;
    }
    if (vip != null && _nextLeft(vom!) == null) {
      vom.t = vip;
      vom.m += sip - som;
      ancestor = v;
    }
    return ancestor;
  }

  void _firstWalk(
      _LayoutNode v,
      List<_LayoutNode> siblings,
      void Function(_LayoutNode) setAncestor,
      _LayoutNode Function() getAncestor) {
    final w = v.index > 0 ? siblings[v.index - 1] : null;
    if (v.children.isNotEmpty) {
      _executeShifts(v);
      final midpoint = (v.children.first.z + v.children.last.z) / 2;
      if (w != null) {
        v.z = w.z + _separation(v, w);
        v.m = v.z - midpoint;
      } else {
        v.z = midpoint;
      }
    } else if (w != null) {
      v.z = w.z + _separation(v, w);
    }
    setAncestor(_apportion(v, w, getAncestor(), siblings));
  }

  void _walkAfter(
      _LayoutNode v,
      List<_LayoutNode> siblings,
      void Function(_LayoutNode) setAncestor,
      _LayoutNode Function() getAncestor) {
    for (final child in v.children) {
      _walkAfter(child, v.children, (a) => v.ancestorA = a,
          () => v.ancestorA ?? v.children.first);
    }
    _firstWalk(v, siblings, setAncestor, getAncestor);
  }

  void _secondWalk(_LayoutNode v, double parentM) {
    v.x = (v.z + parentM) * _nodeSize.width;
    v.y = v.depth * _nodeSize.height;
    v.m += parentM;
    for (final child in v.children) {
      _secondWalk(child, v.m);
    }
  }

  _LayoutNode _layout() {
    final root = _buildLayout(_root, null, 0, 0, null);
    _LayoutNode? rootAncestor;
    _walkAfter(
        root, [root], (a) => rootAncestor = a, () => rootAncestor ?? root);
    _secondWalk(root, -root.z);
    return root;
  }

  // ---- Viewport -----------------------------------------------------------

  /// Same initial fit as the web `centerTree`.
  void _center(double width) {
    final zoom = math.max(_minScale, math.min(1.0, (width - 32) / 650));
    _setView(width / 2 - 80 * zoom, width < 640 ? 100 : _initialRootY, zoom);
  }

  void _setView(double x, double y, double zoom) {
    _transform.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(zoom, zoom, zoom, 1);
  }

  /// Web zoom buttons keep the root translate and only change scale.
  void _zoomBy(double delta) {
    final matrix = _transform.value;
    final zoom = matrix.getMaxScaleOnAxis();
    final next = (zoom + delta).clamp(_minScale, _maxScale);
    final translation = matrix.getTranslation();
    _setView(translation.x, translation.y, next);
  }

  // ---- Build --------------------------------------------------------------

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: C.border)),
        clipBehavior: Clip.antiAlias,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (widget.toolbar != null) widget.toolbar!,
          Stack(children: [
            widget.viewMode == TreeViewMode.tree
                ? _canvasView(context)
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: _TreeList(
                      node: _root,
                      onToggle: _toggle,
                      onDetails: widget.onDetails,
                      onPlace: widget.onPlace,
                    )),
            if (_loading.isNotEmpty)
              const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: LinearProgressIndicator(
                      minHeight: 2,
                      color: _primary,
                      backgroundColor: C.lavender)),
          ]),
        ]),
      );

  Widget _canvasView(BuildContext context) {
    final root = _layout();
    final nodes = <_LayoutNode>[];
    void collect(_LayoutNode node) {
      nodes.add(node);
      node.children.forEach(collect);
    }

    collect(root);

    // Content space: tree coordinates shifted so every node box is positive.
    var minX = 0.0, maxX = 0.0, maxY = 0.0;
    for (final node in nodes) {
      minX = math.min(minX, node.x - _partnerOrigin.dx);
      maxX = math.max(maxX, node.x + _partnerBox.width);
      maxY = math.max(maxY, node.y + _partnerBox.height);
    }
    final shift = Offset(-minX, _partnerOrigin.dy);
    final contentSize = Size(maxX - minX, maxY + _partnerOrigin.dy);

    final height = math.max(440.0, MediaQuery.sizeOf(context).height - 320);

    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (_viewportWidth != width) {
          _viewportWidth = width;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _center(width);
          });
        }
        return ColoredBox(
          color: _canvas,
          child: Stack(children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _transform,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(double.infinity),
                minScale: _minScale,
                maxScale: _maxScale,
                // The root is the child's origin, so the matrix is exactly the
                // web `translate(x y) scale(zoom)`.
                child: Transform.translate(
                  offset: -shift,
                  child: SizedBox(
                    width: contentSize.width,
                    height: contentSize.height,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(
                          child: CustomPaint(
                              painter: _LinksPainter(nodes, shift))),
                      for (final node in nodes)
                        _positioned(context, node, shift),
                    ]),
                  ),
                ),
              ),
            ),
            Positioned(top: 12, right: 12, child: _zoomControls(context)),
            Positioned(
                left: 12,
                bottom: 12,
                child: IgnorePointer(
                    child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: C.surface.withValues(alpha: .9),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(tr(context, 'office.tree.gesture'),
                      style: const TextStyle(color: C.muted, fontSize: 14)),
                ))),
          ]),
        );
      }),
    );
  }

  Widget _positioned(BuildContext context, _LayoutNode node, Offset shift) {
    final center = Offset(node.x, node.y) + shift;
    final partner = node.partner;
    if (partner == null) {
      final slot = node.slot!;
      return Positioned(
        left: center.dx - _emptyOrigin.dx,
        top: center.dy - _emptyOrigin.dy,
        width: _emptyBox.width,
        height: _emptyBox.height,
        child: _EmptySlot(
            side: slot.side,
            onAdd: () => widget.onPlace(slot.parentId, slot.side)),
      );
    }
    return Positioned(
      left: center.dx - _partnerOrigin.dx,
      top: center.dy - _partnerOrigin.dy,
      width: _partnerBox.width,
      height: _partnerBox.height,
      child: _PartnerNode(
        data: partner.data,
        expanded: partner.expanded,
        onToggle: () => _toggle(partner.id),
        onDetails: () => widget.onDetails(partner.data),
      ),
    );
  }

  Widget _zoomControls(BuildContext context) {
    Widget button(String icon, String label, VoidCallback onTap) => Tooltip(
          message: tr(context, label),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              hoverColor: C.lavenderSoft,
              child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                      child: LucideIcon(icon,
                          size: 18, strokeWidth: 1.75, color: C.ink))),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A10101C), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(
              color: Color(0x0A10101C), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, spacing: 2, children: [
        button(Lucide.minus, 'office.tree.zoomOut', () => _zoomBy(-.15)),
        button(Lucide.plus, 'office.tree.zoomIn', () => _zoomBy(.15)),
        button(Lucide.locateFixed, 'office.tree.resetView',
            () => _center(_viewportWidth ?? 0)),
      ]),
    );
  }
}

/// Straight parent→child connectors (web `.tree-connection`).
class _LinksPainter extends CustomPainter {
  _LinksPainter(this.nodes, this.shift);
  final List<_LayoutNode> nodes;
  final Offset shift;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _primary.withValues(alpha: .22)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final node in nodes) {
      for (final child in node.children) {
        canvas.drawLine(Offset(node.x, node.y) + shift,
            Offset(child.x, child.y) + shift, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_LinksPainter old) => true;
}

/// Port of the web `TreeNodeView`; children are placed relative to
/// [_partnerOrigin], the avatar centre.
class _PartnerNode extends StatelessWidget {
  const _PartnerNode(
      {required this.data,
      required this.expanded,
      required this.onToggle,
      required this.onDetails});
  final JsonMap data;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final id = data['publicId'] as String;
    final name = '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim();
    final active = data['activity']?['is_active'] == true;
    final code = data['status']?['code'] as String? ?? 'none';
    const o = _partnerOrigin;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(
        left: 0,
        top: 0,
        width: 270,
        height: 94,
        child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Semantics(
                button: true, label: '$name, ID $id', child: const SizedBox())),
      ),
      Positioned(
          left: o.dx - 28,
          top: o.dy - 28,
          child: const IgnorePointer(
              child:
                  CustomPaint(size: Size(56, 56), painter: _AvatarPainter()))),
      Positioned(
        left: o.dx + 20 - 8,
        top: o.dy + 20 - 8,
        child: IgnorePointer(
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? _emerald : C.muted,
                border: Border.all(color: Colors.white, width: 2)),
          ),
        ),
      ),
      if (code != 'none')
        Positioned(
            left: o.dx - 35,
            top: o.dy - 35,
            width: 22,
            height: 22,
            child: IgnorePointer(
                child: Image.asset(statusIcon(code),
                    cacheWidth: 66, fit: BoxFit.contain))),
      Positioned(
        left: o.dx + 44,
        top: o.dy - 31,
        width: 150,
        height: 62,
        // Clipped like the web foreignObject when large text overflows it.
        child: IgnorePointer(
            child: ClipRect(
          child: OverflowBox(
            maxHeight: double.infinity,
            alignment: Alignment.centerLeft,
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: _primaryDeep,
                          fontSize: 15,
                          height: 18 / 15,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('ID: $id',
                      style: const TextStyle(
                          color: C.muted, fontSize: 13, height: 16 / 13)),
                ]),
          ),
        )),
      ),
      // Info button (web: translate(208 -10), r=11), with a 44pt touch target.
      Positioned(
        left: o.dx + 208 - 22,
        top: o.dy - 10 - 22,
        width: 44,
        height: 44,
        child: Semantics(
          button: true,
          label: tr(context, 'office.tree.information')
              .replaceAll('{{name}}', name),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDetails,
            child: const Center(
                child:
                    CustomPaint(size: Size(22, 22), painter: _InfoPainter())),
          ),
        ),
      ),
      // Collapse / expand (web: translate(0 61), r=10).
      Positioned(
        left: o.dx - 20,
        top: o.dy + 61 - 20,
        width: 40,
        height: 40,
        child: Semantics(
          button: true,
          label: tr(context,
              expanded ? 'office.tree.collapse' : 'office.tree.expand'),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Center(
                child: CustomPaint(
                    size: const Size(20, 20),
                    painter: _PlusPainter(
                        radius: 10, arm: 4, stroke: 1.8, vertical: !expanded))),
          ),
        ),
      ),
    ]);
  }
}

/// Port of the web `EmptyTreeSlot`; origin is the add button centre.
class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.side, required this.onAdd});
  final String side;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    const o = _emptyOrigin;
    final label = tr(context, side == 'left' ? 'ui.addLeft' : 'ui.addRight');
    return Semantics(
      button: true,
      label: '$label. ${tr(context, 'ui.emptyBranch')}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onAdd,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: o.dx - 34,
              top: o.dy - 34,
              child: const CustomPaint(
                  size: Size(68, 68),
                  painter: _PlusPainter(
                      radius: 27,
                      arm: 7,
                      stroke: 2.2,
                      vertical: true,
                      ring: 32))),
          // SVG text is baseline-positioned at y=-5 and y=15.
          Positioned(
            left: o.dx + 44,
            top: o.dy - 5 - 14,
            right: 0,
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: _primaryDeep,
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: FontWeight.w700)),
          ),
          Positioned(
            left: o.dx + 44,
            top: o.dy + 15 - 12,
            right: 0,
            child: Text(tr(context, 'ui.emptyBranch'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: C.muted,
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: FontWeight.w500)),
          ),
        ]),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  const _AvatarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.drawCircle(Offset.zero, 28, Paint()..color = C.lavender);
    final figure = Paint()..color = _primary.withValues(alpha: .6);
    canvas.drawCircle(const Offset(0, -7), 8, figure);
    canvas.drawPath(
        Path()
          ..moveTo(-16, 17)
          ..cubicTo(-15, 7, -8, 2, 0, 2)
          ..cubicTo(8, 2, 15, 7, 16, 17)
          ..close(),
        figure);
  }

  @override
  bool shouldRepaint(_AvatarPainter old) => false;
}

class _InfoPainter extends CustomPainter {
  const _InfoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, 11, Paint()..color = C.lavender);
    canvas.drawCircle(
        c,
        6.5,
        Paint()
          ..color = _primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    final dot = Paint()..color = _primary;
    canvas.drawCircle(c + const Offset(0, -2.6), .9, dot);
    canvas.drawLine(
        c + const Offset(0, -.6),
        c + const Offset(0, 2.9),
        Paint()
          ..color = _primary
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_InfoPainter old) => false;
}

class _PlusPainter extends CustomPainter {
  const _PlusPainter(
      {required this.radius,
      required this.arm,
      required this.stroke,
      required this.vertical,
      this.ring});
  final double radius, arm, stroke;
  final bool vertical;
  final double? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (ring != null) {
      canvas.drawCircle(
          c,
          ring!,
          Paint()
            ..color = _primary.withValues(alpha: .15)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
    canvas.drawCircle(c, radius, Paint()..color = _primary);
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c + Offset(-arm, 0), c + Offset(arm, 0), line);
    if (vertical) {
      canvas.drawLine(c + Offset(0, -arm), c + Offset(0, arm), line);
    }
  }

  @override
  bool shouldRepaint(_PlusPainter old) =>
      old.vertical != vertical || old.radius != radius;
}

/// Port of the web `TreeMobileList`: nested rows with gold branch rails.
class _TreeList extends StatelessWidget {
  const _TreeList(
      {required this.node,
      required this.onToggle,
      required this.onDetails,
      required this.onPlace});
  final _Partner node;
  final ValueChanged<String> onToggle;
  final ValueChanged<JsonMap> onDetails;
  final void Function(String parentId, String side) onPlace;

  @override
  Widget build(BuildContext context) {
    final data = node.data;
    final first = '${data['firstName'] ?? ''}';
    final last = '${data['lastName'] ?? ''}';
    final name = '$first $last'.trim();
    final active = data['activity']?['is_active'] == true;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            decoration: BoxDecoration(
                color: C.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.border)),
            child: Row(spacing: 8, children: [
              Expanded(
                child: Semantics(
                  button: true,
                  expanded: node.expanded,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onToggle(node.id),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Row(spacing: 12, children: [
                        LucideIcon(
                            node.expanded
                                ? Lucide.chevronDown
                                : Lucide.chevronRight,
                            size: 18,
                            color: _primary),
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: Stack(children: [
                            Container(
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                  color: C.lavender, shape: BoxShape.circle),
                              child: Text(
                                  '${first.isEmpty ? '' : first[0]}'
                                  '${last.isEmpty ? '' : last[0]}',
                                  style: const TextStyle(
                                      color: _primary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Semantics(
                                label: tr(
                                    context,
                                    active
                                        ? 'commerce.active'
                                        : 'commerce.inactive'),
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: active ? _emerald : C.muted,
                                      border: Border.all(
                                          color: Colors.white, width: 2)),
                                ),
                              ),
                            ),
                          ]),
                        ),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name,
                                    style: const TextStyle(
                                        color: C.ink,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text('ID ${node.id}',
                                    style: const TextStyle(
                                        color: C.muted, fontSize: 14)),
                              ]),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: tr(context, 'office.tree.information')
                    .replaceAll('{{name}}', name),
                child: InkResponse(
                  onTap: () => onDetails(data),
                  radius: 22,
                  highlightColor: C.lavenderSoft,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                        child: LucideIcon(Lucide.info,
                            size: 19, strokeWidth: 1.75, color: _primary)),
                  ),
                ),
              ),
            ]),
          ),
          if (node.expanded)
            for (final slot in node.children)
              Container(
                margin: const EdgeInsets.only(left: 12),
                padding: const EdgeInsets.only(left: 12),
                decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: _gold, width: 2))),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                            tr(
                                context,
                                slot.side == 'left'
                                    ? 'ui.leftBranch'
                                    : 'ui.rightBranch'),
                            style: const TextStyle(
                                color: C.muted,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                      ),
                      if (slot.partner != null)
                        _TreeList(
                            node: slot.partner!,
                            onToggle: onToggle,
                            onDetails: onDetails,
                            onPlace: onPlace)
                      else
                        _AddSlotButton(
                            label: tr(
                                context,
                                slot.side == 'left'
                                    ? 'ui.addLeft'
                                    : 'ui.addRight'),
                            onTap: () => onPlace(slot.parentId, slot.side)),
                    ]),
              ),
        ]);
  }
}

class _AddSlotButton extends StatelessWidget {
  const _AddSlotButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter: const _DashedBorderPainter(),
        child: Material(
          color: C.surface,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            highlightColor: C.lavenderSoft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(spacing: 8, children: [
                  const LucideIcon(Lucide.plus, size: 18, color: _primary),
                  Expanded(
                    child: Text(label,
                        style: const TextStyle(
                            color: _primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// CSS `border: 1px dashed line-strong` with the control radius.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _lineStrong
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5), const Radius.circular(14)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 6) {
        canvas.drawPath(metric.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => false;
}
