import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:media_player/mydrawer.dart';
import 'global.dart';
import 'vidplayer.dart';
import 'popup.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> with TickerProviderStateMixin {
  TabController? _tabController;

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _updateTabController(int length) {
    final oldController = _tabController;
    _tabController = TabController(length: length, vsync: this);
    oldController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<Section>>(
      valueListenable: sectionBox.listenable(),
      builder: (context, box, _) {
        final sections = box.values.toList();

        if (sections.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text("Library")),
            body: const Center(child: Text("No libraries available")),
          );
        }

        // Update TabController safely if null or length changed
        if (_tabController == null || _tabController!.length != sections.length) {
          _updateTabController(sections.length);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text("Library"),
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: [for (final s in sections) Tab(text: s.name)],
            ),
          ),
          drawer: const Mydrawer(),
          body: TabBarView(
            controller: _tabController,
            children: [for (final s in sections) _buildSectionTab(s)],
          ),
        );
      },
    );
  }

  Widget _buildSectionTab(Section section) {
    final videos = section.videos.toList();

    if (videos.isEmpty) {
      return const Center(child: Text("No videos in this library"));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: Container(
              width: 60,
              height: 50,
              color: Colors.grey.shade300,
              child: const Icon(Icons.play_circle_fill, size: 30),
            ),
            title: Text(
              video.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              "${_formatDuration(video.currentPlaybackTime)} / ${_formatDuration(video.length)}",
            ),
            trailing: VideoOptionsMenu(video: video),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoPlayerPage(video: video),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);

    if (hours > 0) {
      return "${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}";
    } else {
      return "${twoDigits(minutes)}:${twoDigits(seconds)}";
    }
  }
}
