import 'package:flutter/material.dart';
import 'package:media_player/mydrawer.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'global.dart';

class YouTubePlayerPage extends StatefulWidget {
  final String videoId;
  const YouTubePlayerPage({super.key, required this.videoId});

  @override
  State<YouTubePlayerPage> createState() => _YouTubePlayerPageState();
}

class _YouTubePlayerPageState extends State<YouTubePlayerPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    final url = "https://www.youtube.com/embed/${widget.videoId}?autoplay=1";

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, theme, _) {
        final isDark = theme == ThemeMode.dark;

        return Scaffold(
          appBar: AppBar(
            title: const Text("YouTube Player"),
          ),
          drawer: Mydrawer(),
          body: WebViewWidget(controller: _controller),
        );
      },
    );
  }
}
