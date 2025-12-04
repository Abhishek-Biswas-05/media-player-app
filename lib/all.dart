import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart'; // <-- needed for .listenable()

import 'package:media_player/global.dart';
import 'package:media_player/mydrawer.dart';
import 'package:media_player/popup.dart';
import 'package:media_player/vidplayer.dart';
import 'permissionhandler.dart';

class VideoListPage extends StatefulWidget {
  final String? appBarTitle;

  const VideoListPage({super.key, this.appBarTitle});

  @override
  State<VideoListPage> createState() => _VideoListPageState();
}

class _VideoListPageState extends State<VideoListPage> {
  String _searchQuery = "";
  String _sortBy = "name";
  bool _isAscending = true;

  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showScrollToTop) {
        setState(() => _showScrollToTop = true);
      } else if (_scrollController.offset <= 300 && _showScrollToTop) {
        setState(() => _showScrollToTop = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _refreshPermissions() async {
    permissionAsked = false;
    await checkAndHandlePermissions(context);
    setState(() {}); // Optional: re-filter/sort
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<VideoModel>>(
      valueListenable: videoBox.listenable(),
      builder: (context, box, _) {
        List<VideoModel> videos = box.values.toList();

        // Apply search filter
        List<VideoModel> filtered = videos.where((v) {
          return _searchQuery.isEmpty ||
              v.name.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        // Apply sort
        filtered.sort((a, b) {
          int result;
          switch (_sortBy) {
            case "length":
              result = a.length.compareTo(b.length);
              break;
            case "lastPlayed":
              result = a.lastPlayed.compareTo(b.lastPlayed);
              break;
            default:
              result = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          }
          return _isAscending ? result : -result;
        });

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.appBarTitle ?? "My Videos"),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refreshPermissions,
              ),
            ],
          ),
          drawer: const Mydrawer(),
          backgroundColor: metallicBackground(context),
          body: Stack(
            children: [
              Column(
                children: [
                  // Search + Sort
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: "Search videos...",
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(12)),
                              ),
                            ),
                            onChanged: (val) {
                              setState(() => _searchQuery = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        StickySortMenu(
                          sortBy: _sortBy,
                          isAscending: _isAscending,
                          onSortChange: (sortBy, ascending) {
                            setState(() {
                              _sortBy = sortBy;
                              _isAscending = ascending;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  // Video list
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(child: Text("No videos found"))
                        : ListView.builder(
                      controller: _scrollController,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final video = filtered[index];
                        return _buildVideoCard(video);
                      },
                    ),
                  ),
                ],
              ),

              // Scroll-to-top button
              if (_showScrollToTop)
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: FloatingActionButton(
                    onPressed: () {
                      _scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                      );
                    },
                    child: const Icon(Icons.arrow_upward),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVideoCard(VideoModel video) {
    final current = _formatDuration(video.currentPlaybackTime);
    final total = _formatDuration(video.length);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VideoPlayerPage(video: video),
            ),
          );
        },
        child: Row(
          children: [
            Container(
              width: 100,
              height: 70,
              color: Colors.grey.shade300,
              child: const Icon(Icons.play_circle_fill, size: 40),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text("$current / $total",
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            VideoOptionsMenu(video: video),
          ],
        ),
      ),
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

/// Sticky sort menu
class StickySortMenu extends StatefulWidget {
  final String sortBy;
  final bool isAscending;
  final void Function(String sortBy, bool isAscending) onSortChange;

  const StickySortMenu({
    super.key,
    required this.sortBy,
    required this.isAscending,
    required this.onSortChange,
  });

  @override
  State<StickySortMenu> createState() => _StickySortMenuState();
}

class _StickySortMenuState extends State<StickySortMenu> {
  OverlayEntry? _overlayEntry;
  late String currentSort;
  late bool currentAscending;

  @override
  void initState() {
    super.initState();
    currentSort = widget.sortBy;
    currentAscending = widget.isAscending;
  }

  void _closeMenu() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _toggleMenu() {
    if (_overlayEntry == null) {
      currentSort = widget.sortBy;
      currentAscending = widget.isAscending;
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
    } else {
      _closeMenu();
    }
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.of(context).size;

    double left = offset.dx;
    const double menuWidth = 180;
    if (left + menuWidth > screenSize.width - 8) {
      left = screenSize.width - menuWidth - 8;
    }
    double top = offset.dy + size.height + 5;

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeMenu,
        child: Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: menuWidth,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: StatefulBuilder(
                  builder: (context, setOverlayState) {
                    Widget buildItem(String key, String label) {
                      return ListTile(
                        title: Text(label),
                        trailing: currentSort == key
                            ? Icon(
                          currentAscending
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color: Theme.of(context).iconTheme.color,
                          size: 18,
                        )
                            : null,
                        onTap: () {
                          setOverlayState(() {
                            if (currentSort == key) {
                              currentAscending = !currentAscending;
                            } else {
                              currentSort = key;
                              currentAscending = true;
                            }
                          });
                          widget.onSortChange(currentSort, currentAscending);
                        },
                      );
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildItem("name", "Name"),
                        buildItem("length", "Length"),
                        buildItem("lastPlayed", "Last Watched"),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.sort),
      onPressed: _toggleMenu,
    );
  }
}
