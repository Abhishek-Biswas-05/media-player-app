import 'package:flutter/material.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'global.dart';

class VideoPlayerPage extends StatefulWidget {
  final VideoModel video;

  const VideoPlayerPage({super.key, required this.video});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late BetterPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _setupPlayer(widget.video);
  }

  void _setupPlayer(VideoModel video) {
    final dataSource = BetterPlayerDataSource.file(
      video.path,
      notificationConfiguration: BetterPlayerNotificationConfiguration(
        showNotification: true,
        title: video.name, // title shown in system notification
      ),
    );

    _controller = BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: true,
        fullScreenByDefault: false,
        allowedScreenSleep: false,
        fit: BoxFit.contain,
        deviceOrientationsAfterFullScreen: [], // let system handle rotation
        controlsConfiguration: BetterPlayerControlsConfiguration(
          enableOverflowMenu: true,
          enablePlaybackSpeed: true,
          enableProgressBar: true,
          enableProgressText: true,
          enablePlayPause: true,
          enableFullscreen: true,
          enableSkips: true,
          enableMute: true,
        ),
      ),
      betterPlayerDataSource: dataSource,
    );

    _controller.addEventsListener((event) async {
      if (event.betterPlayerEventType == BetterPlayerEventType.initialized) {
        // Seek to last playback
        _controller.seekTo(video.currentPlaybackTime);

        // Delay slightly to let player fully initialize
        Future.delayed(const Duration(milliseconds: 100), () {
          _controller.play(); // now autoplay works
        });
      } else if (event.betterPlayerEventType == BetterPlayerEventType.finished) {
        await _updateVideoHive(video, video.length);
      }
    });

  }

  Future<void> _updateVideoHive(VideoModel video, Duration position) async {
    video.currentPlaybackTime =
    position >= video.length ? Duration.zero : position;
    video.lastPlayed = DateTime.now();
    video.playCount += 1;
    await video.save();
  }

  @override
  void dispose() {
    _updateVideoHive(
        widget.video, _controller.videoPlayerController!.value.position);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BetterPlayer(controller: _controller),
    );
  }
}
