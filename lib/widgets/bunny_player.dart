import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../core/l10n.dart';

/// Origin the player page is loaded from. Bunny libraries may restrict
/// embedding to allowed referrers, so it is the website's origin.
const playerOrigin = String.fromEnvironment('WEB_ORIGIN',
    defaultValue: 'https://foreverlife.pro');

/// The Bunny Stream embed (a signed, short-lived URL from Laravel) with
/// resume and progress tracking through Bunny's player.js, as on the website:
/// the position is saved about every 15 seconds, on pause, at the end and
/// when the player closes. Laravel keeps the maximum.
class BunnyPlayer extends StatefulWidget {
  const BunnyPlayer(
      {super.key,
      required this.playerUrl,
      required this.initialSeconds,
      required this.durationSeconds,
      required this.onProgress});
  final String playerUrl;
  final int initialSeconds, durationSeconds;
  final Future<void> Function(int seconds, bool completed) onProgress;

  @override
  State<BunnyPlayer> createState() => _BunnyPlayerState();
}

class _BunnyPlayerState extends State<BunnyPlayer> {
  late final WebViewController controller;
  double latest = 0;
  int saved = 0;
  bool failed = false, completedSent = false;
  ({int seconds, bool completed})? pending;
  bool inFlight = false;

  @override
  void initState() {
    super.initState();
    saved = widget.initialSeconds;
    latest = widget.initialSeconds.toDouble();
    final params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{})
        : const PlatformWebViewControllerCreationParams();
    controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..addJavaScriptChannel('MitiPlayer', onMessageReceived: _onMessage)
      ..setNavigationDelegate(NavigationDelegate(
          // Only the player itself may load; links inside it stay put.
          onNavigationRequest: (request) =>
              request.url.startsWith('https://player.mediadelivery.net/') ||
                      request.url.startsWith(playerOrigin) ||
                      request.url == 'about:blank'
                  ? NavigationDecision.navigate
                  : NavigationDecision.prevent))
      ..loadHtmlString(_page(), baseUrl: '$playerOrigin/');
  }

  String _page() {
    final src =
        const HtmlEscape(HtmlEscapeMode.attribute).convert(widget.playerUrl);
    final start = widget.initialSeconds > 3 &&
            widget.durationSeconds > 0 &&
            widget.initialSeconds < widget.durationSeconds - 5
        ? widget.initialSeconds
        : 0;
    return '''<!doctype html><html><head>
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1">
<style>html,body{margin:0;height:100%;background:#000;overflow:hidden}iframe{position:absolute;inset:0;width:100%;height:100%;border:0}</style>
<script src="https://assets.mediadelivery.net/playerjs/playerjs-latest.min.js"></script>
</head><body>
<iframe id="player" src="$src" allow="accelerometer;gyroscope;autoplay;encrypted-media;picture-in-picture;fullscreen" allowfullscreen></iframe>
<script>
function send(m){MitiPlayer.postMessage(JSON.stringify(m));}
try{
  var player=new playerjs.Player(document.getElementById('player'));
  player.on('ready',function(){ if($start>0){player.setCurrentTime($start);} });
  player.on('timeupdate',function(v){send({e:'time',s:Number(v.seconds)||0,d:Number(v.duration)||0});});
  player.on('pause',function(){send({e:'pause'});});
  player.on('ended',function(){send({e:'ended'});});
  player.on('error',function(){send({e:'error'});});
}catch(e){send({e:'error'});}
</script></body></html>''';
  }

  void _onMessage(JavaScriptMessage message) {
    final data = jsonDecode(message.message) as Map<String, dynamic>;
    switch (data['e']) {
      case 'time':
        latest = (data['s'] as num).toDouble();
        final duration = (data['d'] as num).toDouble() > 0
            ? (data['d'] as num).toDouble()
            : widget.durationSeconds.toDouble();
        if (latest - saved >= 15) _persist(latest.floor(), false);
        if (duration > 0 && latest >= duration - 2 && !completedSent) {
          completedSent = true;
          _persist(duration.floor(), true);
        }
      case 'pause':
        _persist(latest.floor(), false);
      case 'ended':
        completedSent = true;
        _persist(
            widget.durationSeconds > 0
                ? widget.durationSeconds
                : latest.floor(),
            true);
      case 'error':
        if (mounted) setState(() => failed = true);
    }
  }

  Future<void> _persist(int seconds, bool completed) async {
    pending = (seconds: seconds, completed: completed);
    if (inFlight) return;
    inFlight = true;
    try {
      while (pending != null) {
        final current = pending!;
        pending = null;
        try {
          await widget.onProgress(current.seconds, current.completed);
          if (current.seconds > saved) saved = current.seconds;
        } catch (_) {
          // The next save carries the position again.
        }
      }
    } finally {
      inFlight = false;
    }
  }

  @override
  void dispose() {
    if (latest.floor() > saved) {
      unawaited(
          widget.onProgress(latest.floor(), false).catchError((Object _) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(fit: StackFit.expand, children: [
            const ColoredBox(color: Colors.black),
            WebViewWidget(controller: controller),
            if (failed)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  color: Colors.black87,
                  padding: const EdgeInsets.all(10),
                  child: Text(tr(context, 'miti.player.error'),
                      style: const TextStyle(color: Colors.white)),
                ),
              ),
          ]),
        ),
      );
}
