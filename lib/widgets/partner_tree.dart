import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import 'ui.dart';

class PartnerTree extends StatefulWidget {
  const PartnerTree(
      {super.key,
      required this.root,
      required this.loadChildren,
      required this.onDetails,
      required this.onPlace});
  final JsonMap root;
  final Future<JsonMap> Function(String) loadChildren;
  final ValueChanged<JsonMap> onDetails;
  final void Function(String parentId, String side) onPlace;

  @override
  State<PartnerTree> createState() => _PartnerTreeState();
}

class _PartnerTreeState extends State<PartnerTree> {
  final _graph = Graph()..isTree = true;
  final _controller = GraphViewController();
  final _config = BuchheimWalkerConfiguration()
    ..siblingSeparation = 32
    ..subtreeSeparation = 48
    ..levelSeparation = 70
    ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;
  final Map<String, JsonMap> _partners = {};
  final Map<String, (String, String)> _slots = {};
  final Set<String> _loading = {};

  @override
  void initState() {
    super.initState();
    _addPartner(widget.root);
  }

  Node _addPartner(JsonMap partner) {
    final id = partner['publicId'] as String;
    _partners[id] = partner;
    final node = Node.Id(id);
    _graph.addNode(node);
    if (partner['isExpanded'] == true) _addChildren(node, partner);
    return node;
  }

  void _addChildren(Node parent, JsonMap partner) {
    final children = (partner['children'] as List? ?? []).cast<JsonMap>();
    for (final side in ['left', 'right']) {
      final branch =
          children.where((child) => child['position'] == side).firstOrNull;
      final data = branch?['node'] as JsonMap?;
      if (data != null) {
        _graph.addEdge(parent, _addPartner(data));
      } else {
        final key = '${partner['publicId']}:$side';
        _slots[key] = (partner['publicId'] as String, side);
        _graph.addEdge(parent, Node.Id(key));
      }
    }
  }

  Future<void> _toggle(Node node, JsonMap partner) async {
    final id = partner['publicId'] as String;
    if (_loading.contains(id)) return;
    if (partner['isExpanded'] == true) {
      setState(() {
        _controller.toggleNodeExpanded(_graph, node);
        _controller.removeCollapsingNodes();
      });
      return;
    }
    setState(() => _loading.add(id));
    try {
      final loaded = await widget.loadChildren(id);
      if (!mounted) return;
      setState(() {
        _partners[id] = loaded;
        _addChildren(node, loaded);
        _controller.forceRecalculation();
      });
    } catch (error) {
      if (mounted) showNotice(context, message: error.toString());
    } finally {
      if (mounted) setState(() => _loading.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: (MediaQuery.sizeOf(context).height * .7).clamp(420.0, 700.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: ColoredBox(
              color: C.lavender.withAlpha(100),
              child: Stack(children: [
                Positioned.fill(
                    child: GraphView.builder(
                  graph: _graph,
                  algorithm: BuchheimWalkerAlgorithm(
                      _config, TreeEdgeRenderer(_config)),
                  controller: _controller,
                  autoZoomToFit: true,
                  animated: false,
                  paint: Paint()
                    ..color = C.purple.withAlpha(100)
                    ..strokeWidth = 2
                    ..style = PaintingStyle.stroke,
                  builder: (node) {
                    final id = node.key!.value as String;
                    final slot = _slots[id];
                    if (slot != null) {
                      return SizedBox(
                        width: 270,
                        height: 150,
                        child: Center(
                            child: OutlinedButton.icon(
                          onPressed: () => widget.onPlace(slot.$1, slot.$2),
                          icon: const Icon(Icons.person_add_outlined),
                          label: Text(tr(
                              context,
                              slot.$2 == 'left'
                                  ? 'leftBranch'
                                  : 'rightBranch')),
                        )),
                      );
                    }
                    final partner = _partners[id]!;
                    final active = partner['activity']?['is_active'] == true;
                    return SizedBox(
                      width: 270,
                      height: 150,
                      child: WhiteCard(
                          padding: const EdgeInsets.all(10),
                          child: Column(children: [
                            Row(children: [
                              CircleAvatar(
                                  backgroundColor: C.lavender,
                                  child: Icon(Icons.person_outline,
                                      color: active ? C.green : C.muted)),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(
                                        '${partner['firstName']} ${partner['lastName']}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    Text('ID $id',
                                        style: const TextStyle(
                                            color: C.muted, fontSize: 12)),
                                  ])),
                              IconButton(
                                  tooltip: tr(context, 'partnerDetails'),
                                  onPressed: () => widget.onDetails(partner),
                                  icon: const Icon(Icons.info_outline,
                                      color: C.purple, size: 21)),
                            ]),
                            Text(
                                '${tr(context, 'office.status.ranks.${partner['status']?['code'] ?? 'none'}')} · ${tr(context, active ? 'commerce.active' : 'commerce.inactive')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: C.purple, fontSize: 11)),
                            Text(
                                '${formatMoney(partner['leftVolume'] ?? '0')} / ${formatMoney(partner['rightVolume'] ?? '0')} ${tr(context, 'shell.units.points')}',
                                style: const TextStyle(fontSize: 12)),
                            SizedBox(
                                height: 32,
                                child: _loading.contains(id)
                                    ? const Center(
                                        child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2)))
                                    : IconButton(
                                        padding: EdgeInsets.zero,
                                        tooltip: tr(
                                            context,
                                            _controller.isNodeCollapsed(node) ||
                                                    partner['isExpanded'] !=
                                                        true
                                                ? 'office.tree.expand'
                                                : 'office.tree.collapse'),
                                        onPressed: () => _toggle(node, partner),
                                        icon: Icon(
                                            _controller.isNodeCollapsed(node) ||
                                                    partner['isExpanded'] !=
                                                        true
                                                ? Icons.add_circle_outline
                                                : Icons.remove_circle_outline,
                                            color: C.purple))),
                          ])),
                    );
                  },
                )),
                Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: IconButton(
                            tooltip: tr(context, 'office.tree.resetView'),
                            onPressed: _controller.zoomToFit,
                            icon: const Icon(Icons.center_focus_strong,
                                color: C.purple)))),
                Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: IgnorePointer(
                        child: Text(tr(context, 'office.tree.gesture'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: C.muted, fontSize: 11)))),
              ])),
        ),
      );
}
