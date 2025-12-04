import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:media_player/mydrawer.dart';
import 'global.dart';
import 'vidplayer.dart';

class ToHome extends StatelessWidget {
  const ToHome({super.key});

  String formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final videos = videoBox.values.toList();

    // ===== Continue Playing =====
    final continuePlaying = videos.isNotEmpty
        ? (videos..sort((a, b) => b.lastPlayed.compareTo(a.lastPlayed))).first
        : null;

    // ===== Recently Played =====
    final recentlyPlayed = videos
        .where((v) => v.lastPlayed != null)
        .toList()
      ..sort((a, b) => b.lastPlayed.compareTo(a.lastPlayed));
    final recentList = recentlyPlayed.take(5).toList();

    // ===== Most Played =====
    final mostPlayed = videos.toList()..sort((a, b) => b.playCount.compareTo(a.playCount));
    final mostPlayedList = mostPlayed.take(5).toList();

    // Card dimensions
    final double cardHeight = 150;
    final double cardWidth = cardHeight * 1.6; // ~240

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              (context as Element).reassemble();
            },
          )
        ],
      ),
      backgroundColor: metallicBackground(context),
      drawer: Mydrawer(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== Continue Playing =====
              if (continuePlaying != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                  child: Text('Continue Playing', style: Theme.of(context).textTheme.titleMedium),
                ),
                Center(
                  child: VideoCard(
                    video: continuePlaying,
                    width: cardWidth,
                    height: cardHeight,
                  ),
                ),
              ],


              // ===== Recently Played =====
              if (recentList.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
                  child: Text('Recently Played', style: Theme.of(context).textTheme.titleMedium),
                ),
                CarouselSlider(
                  options: CarouselOptions(
                    height: cardHeight,
                    enableInfiniteScroll: false,
                    enlargeCenterPage: false,
                    viewportFraction: 0.6, // peek neighboring cards
                    clipBehavior: Clip.none,
                  ),
                  items: recentList.map((video) {
                    return VideoCard(video: video, width: cardWidth, height: cardHeight);
                  }).toList(),
                ),
              ],

              // ===== Most Played =====
              if (mostPlayedList.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
                  child: Text('Most Played', style: Theme.of(context).textTheme.titleMedium),
                ),
                CarouselSlider(
                  options: CarouselOptions(
                    height: cardHeight,
                    enableInfiniteScroll: false,
                    enlargeCenterPage: false,
                    viewportFraction: 0.6,
                    clipBehavior: Clip.none,
                  ),
                  items: mostPlayedList.map((video) {
                    return VideoCard(video: video, width: cardWidth, height: cardHeight);
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class VideoCard extends StatelessWidget {
  final VideoModel video;
  final double width;
  final double height;

  const VideoCard({
    super.key,
    required this.video,
    required this.width,
    required this.height,
  });

  String formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final iconHeight = height * 0.6;
    final textHeight = height * 0.4;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VideoPlayerPage(video: video),
          ),
        );
      },
      child: Container(
        width: width,
        height: height,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: metallicBackground(context),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Video icon
            SizedBox(
              height: iconHeight,
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Icon(Icons.play_circle_fill, size: iconHeight * 0.6, color: ic(context)),
              ),
            ),
            // Title + playback time
            SizedBox(
              height: textHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: ic(context), fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatDuration(video.currentPlaybackTime)} / ${formatDuration(video.length)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: ic(context).withOpacity(0.7), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
