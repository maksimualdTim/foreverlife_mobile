import 'dart:async';
import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';

class PartnerSuggest extends StatefulWidget {
  const PartnerSuggest({
    super.key,
    required this.label,
    required this.search,
    required this.onSelected,
    this.errorText,
    this.enabled = true,
    this.initialSelection,
  });
  final String label;
  final Future<List<JsonMap>> Function(String) search;
  final ValueChanged<JsonMap?> onSelected;
  final String? errorText;
  final bool enabled;
  final JsonMap? initialSelection;

  @override
  State<PartnerSuggest> createState() => _PartnerSuggestState();
}

class _PartnerSuggestState extends State<PartnerSuggest> {
  final _text = TextEditingController();
  Timer? _debounce;
  int _generation = 0;
  List<JsonMap> _options = [];
  bool _loading = false, _searched = false;
  Object? _error;
  JsonMap? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelection;
    if (_selected case final partner?) {
      _text.text =
          '${partner['firstName']} ${partner['lastName']} · ID ${partner['publicId']}';
    }
  }

  void _changed(String value) {
    _debounce?.cancel();
    final generation = ++_generation;
    widget.onSelected(null);
    setState(() {
      _selected = null;
      _options = [];
      _error = null;
      _searched = false;
      _loading = value.trim().length >= 2;
    });
    if (_loading) {
      _debounce = Timer(const Duration(milliseconds: 300),
          () => _search(value.trim(), generation));
    }
  }

  Future<void> _search(String query, int generation) async {
    try {
      final options = await widget.search(query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _options = options;
        _searched = true;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _select(JsonMap partner) {
    _debounce?.cancel();
    _generation++;
    setState(() {
      _selected = partner;
      _text.text =
          '${partner['firstName']} ${partner['lastName']} · ID ${partner['publicId']}';
      _options = [];
      _searched = false;
      _loading = false;
      _error = null;
    });
    widget.onSelected(partner);
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: _text,
            enabled: widget.enabled,
            onChanged: _changed,
            decoration: InputDecoration(
              labelText: widget.label,
              helperText: tr(context, 'partnerSearchHint'),
              helperMaxLines: 2,
              errorText: widget.errorText,
              errorMaxLines: 5,
              suffixIcon: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)))
                  : _selected != null
                      ? const Icon(Icons.check_circle, color: C.green)
                      : const Icon(Icons.search),
            ),
          ),
          if (_options.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxHeight: 220),
              decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: C.border),
                  borderRadius: BorderRadius.circular(12)),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _options.length,
                itemBuilder: (context, index) {
                  final partner = _options[index];
                  return Material(
                      color: Colors.transparent,
                      child: ListTile(
                        title: Text(
                            '${partner['firstName']} ${partner['lastName']}'),
                        subtitle: Text('ID ${partner['publicId']}'),
                        onTap: widget.enabled ? () => _select(partner) : null,
                      ));
                },
              ),
            ),
          if (_searched && _options.isEmpty)
            Padding(
                padding: const EdgeInsets.all(10),
                child: Text(tr(context, 'noData'))),
          if (_error != null)
            TextButton.icon(
              onPressed: widget.enabled ? () => _changed(_text.text) : null,
              icon: const Icon(Icons.refresh),
              label: Text(tr(context, 'searchRetry')),
            ),
        ]),
      );
}
