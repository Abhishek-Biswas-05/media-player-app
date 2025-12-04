import 'dart:io';
import 'package:flutter/material.dart';
import 'package:media_player/mydrawer.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:path_provider/path_provider.dart';
import 'global.dart';
import 'vidplayer.dart';

class Download extends StatefulWidget {
  final String? videoUrl;

  const Download({super.key, this.videoUrl});

  @override
  State<Download> createState() => _DownloadState();
}

class DownloadItem {
  final String name;
  double progress;
  String status;
  int downloadedMb;
  int totalMb;
  final String videoUrl;
  String? filePath;

  DownloadItem({
    required this.name,
    this.progress = 0,
    this.status = "Downloading",
    this.downloadedMb = 0,
    required this.totalMb,
    required this.videoUrl,
    this.filePath,
  });
}

class _DownloadState extends State<Download> {
  final List<DownloadItem> downloads = [];
  final YoutubeExplode yt = YoutubeExplode();

  late List<VideoModel> downloadedVideos;

  @override
  void initState() {
    super.initState();

    // Start a download if a URL is passed
    if (widget.videoUrl != null) {
      downloadVideo(widget.videoUrl!);
    }

    // Only load already downloaded videos from Hive
    downloadedVideos = videoBox.values.where((v) => v.downloaded).toList();
  }

  @override
  void dispose() {
    yt.close();
    super.dispose();
  }

  Future<void> downloadVideo(String videoUrl) async {
    try {
      var video = await yt.videos.get(videoUrl);
      var manifest = await yt.videos.streamsClient.getManifest(video.id);
      var streamInfo = manifest.muxed.withHighestBitrate();
      if (streamInfo == null) return;

      final stream = yt.videos.streamsClient.get(streamInfo);

      final appDir = await getApplicationDocumentsDirectory();
      final folder = Directory('${appDir.path}/MediaPlayerDownloads');
      if (!await folder.exists()) await folder.create(recursive: true);

      final filePath = "${folder.path}/${video.title}.mp4";
      final file = File(filePath);
      final output = file.openWrite();

      final totalMb = (streamInfo.size.totalBytes / 1024 / 1024).ceil();
      final item = DownloadItem(
        name: video.title,
        totalMb: totalMb,
        videoUrl: videoUrl,
        filePath: filePath,
      );

      setState(() => downloads.add(item));

      int downloadedBytes = 0;
      await for (final data in stream) {
        output.add(data);
        downloadedBytes += data.length;
        item.downloadedMb = (downloadedBytes / 1024 / 1024).ceil();
        item.progress = downloadedBytes / streamInfo.size.totalBytes;
        setState(() {});
      }

      await output.flush();
      await output.close();

      item.status = "Completed";
      item.progress = 1;
      setState(() {});

      // Save to Hive
      final videoModel = VideoModel(
        name: item.name,
        path: item.filePath!,
        length: video.duration ?? Duration.zero,
        currentPlaybackTime: Duration.zero,
        playCount: 0,
        lastPlayed: DateTime.now(),
        isDownloaded: true,
      );
      await videoBox.add(videoModel);

      setState(() => downloadedVideos.add(videoModel));
    } catch (e) {
      print("Download error: $e");
      if (downloads.isNotEmpty) downloads.last.status = "Failed";
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Downloads")),
      drawer: const Mydrawer(),
      body: ListView(
        children: [
          // Ongoing downloads
          ...downloads.map((item) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(item.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(value: item.progress),
                  const SizedBox(height: 4),
                  Text(
                    "${item.downloadedMb} MB / ${item.totalMb} MB • ${item.status}",
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              onTap: item.status == "Completed" && item.filePath != null
                  ? () {
                final videoModel = VideoModel(
                  name: item.name,
                  path: item.filePath!,
                  length: Duration.zero,
                  currentPlaybackTime: Duration.zero,
                  playCount: 0,
                  lastPlayed: DateTime.now(),
                  isDownloaded: true,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideoPlayerPage(video: videoModel),
                  ),
                );
              }
                  : null,
            ),
          )),

          // Already downloaded videos from Hive
          if (downloadedVideos.isNotEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "Downloaded Videos",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ...downloadedVideos.map((video) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(video.name),
              subtitle: Text(
                  "Length: ${video.length.inMinutes} min • Last played: ${video.lastPlayed}"),
              trailing: IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VideoPlayerPage(video: video),
                    ),
                  );
                },
              ),
            ),
          )),
        ],
      ),
    );
  }
}
