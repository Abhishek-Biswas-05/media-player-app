import 'package:flutter/material.dart';
import 'package:media_player/mydrawer.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'download.dart';
import 'global.dart';

class YouTubeSearchPage extends StatefulWidget {
  const YouTubeSearchPage({super.key});

  @override
  State<YouTubeSearchPage> createState() => _YouTubeSearchPageState();
}

class _YouTubeSearchPageState extends State<YouTubeSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  late final WebViewController _webViewController;
  bool _isVideoPage = false;
  String? _currentVideoUrl;

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            setState(() {
              _isVideoPage = url.contains("youtube.com/watch?v=");
              _currentVideoUrl = _isVideoPage ? url : null;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse("https://m.youtube.com")); // initial page
  }

  void _search() {
    String query = _searchController.text.trim();
    String url = query.isEmpty
        ? "https://m.youtube.com"
        : "https://m.youtube.com/results?search_query=${Uri.encodeComponent(query)}";
    _webViewController.loadRequest(Uri.parse(url));
  }

  void _downloadVideo() {
    if (_currentVideoUrl != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Download(videoUrl: _currentVideoUrl),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Not a video page")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, theme, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("YouTube"),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _webViewController.reload(),
              ),
              IconButton(
                icon: const Icon(Icons.download),
                onPressed: _isVideoPage ? _downloadVideo : null,
              ),
            ],
          ),
          drawer: const Mydrawer(),
          body: WebViewWidget(controller: _webViewController),
        );
      },
    );
  }
}
