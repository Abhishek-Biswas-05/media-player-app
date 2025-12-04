// import 'dart:async';
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:hive/hive.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:photo_manager/photo_manager.dart';
//
// part 'global.g.dart'; // GENERATED - run build_runner
//
//
// class DurationAdapter extends TypeAdapter<Duration> {
//   @override
//   final int typeId = 100; // Unique ID (pick one not used elsewhere)
//
//   @override
//   Duration read(BinaryReader reader) {
//     return Duration(microseconds: reader.readInt());
//   }
//
//   @override
//   void write(BinaryWriter writer, Duration obj) {
//     writer.writeInt(obj.inMicroseconds);
//   }
// }
//
// @HiveType(typeId: 0)
// class VideoModel extends HiveObject {
//   @HiveField(0)
//   String name;
//
//   @HiveField(1)
//   String path;
//
//   @HiveField(2)
//   Duration length;
//
//   @HiveField(3)
//   Duration currentPlaybackTime;
//
//   @HiveField(4)
//   DateTime lastPlayed;
//
//   @HiveField(5)
//   int playCount;
//
//
//   @HiveField(6)
//   bool? isDownloaded;
//
//   VideoModel({
//     required this.name,
//     required this.path,
//     required this.length,
//     required this.currentPlaybackTime,
//     required this.lastPlayed,
//     required this.playCount,
//     this.isDownloaded = false,
//   });
// }
//
// extension VideoModelExtension on VideoModel {
//   bool get downloaded => isDownloaded ?? false;
// }
//
// @HiveType(typeId: 1)
// class Section extends HiveObject {
//   @HiveField(0)
//   String name;
//
//   @HiveField(1)
//   HiveList<VideoModel> videos;
//
//   Section({
//     required this.name,
//     required this.videos,
//   });
// }
//
// // Globals
// late Box<VideoModel> videoBox;
// late Box<Section> sectionBox;
// late Box settingsBox;
//
//
// ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
//
// // Init Hive & open boxes
// Future<void> initHive() async {
//   await Hive.initFlutter();
//
//   Hive.registerAdapter(VideoModelAdapter());
//   Hive.registerAdapter(DurationAdapter());
//   Hive.registerAdapter(SectionAdapter());
//
//   videoBox = await Hive.openBox<VideoModel>('videosBox');
//   sectionBox = await Hive.openBox<Section>('sectionsBox');
//   settingsBox = await Hive.openBox('settingsBox');
//
//   final savedThemeIndex = settingsBox.get('themeMode', defaultValue: 0) as int;
//   themeNotifier.value = ThemeMode.values[savedThemeIndex];
// }
//
// // Permission request with dialog on denial
// Future<bool> checkAndRequestPermission(BuildContext context) async {
//   final PermissionState result = await PhotoManager.requestPermissionExtend();
//
//   if (result == PermissionState.authorized || result == PermissionState.limited) {
//     // ✅ Permission granted
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Permission granted')),
//     );
//     return true;
//   }
//
//   // ❌ Permission denied — do nothing extra, just return false
//   return false;
// }
//
//
// // Fetch videos from device, assume permission granted
// Future<List<AssetEntity>> fetchVideos() async {
//   final videoAlbums =
//   await PhotoManager.getAssetPathList(type: RequestType.video);
//
//   final List<AssetEntity> allVideos = [];
//
//   for (final album in videoAlbums) {
//     final videos = await album.getAssetListPaged(page: 0, size: 1000);
//     allVideos.addAll(videos);
//   }
//
//   return allVideos;
// }
//
// // Sync device videos into Hive
// Future<void> syncDeviceVideosToHive() async {
//   print('syncDeviceVideosToHive called');
//
//   try {
//     final videos = await fetchVideos();
//
//     // Map current Hive videos by their path for quick lookup
//     final Map<String, VideoModel> currentVideoMap = {
//       for (var v in videoBox.values) v.path: v,
//     };
//
//     final Set<String> deviceVideoPaths = {};
//
//     // Add new videos from device
//     for (final video in videos) {
//       final file = await video.file;
//       if (file == null) continue;
//
//       final path = file.path;
//       deviceVideoPaths.add(path);
//
//       if (!currentVideoMap.containsKey(path)) {
//         final videoModel = VideoModel(
//           name: path.split('/').last,
//           path: path,
//           length: Duration(seconds: video.duration),
//           currentPlaybackTime: Duration.zero,
//           lastPlayed: DateTime.now(),
//           playCount: 0,
//           isDownloaded: false, // mark as not downloaded
//         );
//
//         await videoBox.add(videoModel);
//         print('Added new video: ${videoModel.name}');
//         currentVideoMap[path] = videoModel;
//       }
//     }
//
//     // Get app download folder path
//     final appDir = await getApplicationDocumentsDirectory();
//     final downloadFolder = Directory('${appDir.path}/MediaPlayerDownloads').path;
//
//     // Remove Hive videos that are not on device and not downloaded
//     final List<int> keysToDelete = [];
//     for (final entry in videoBox.toMap().entries) {
//       final videoPath = entry.value.path;
//       if (!deviceVideoPaths.contains(videoPath) &&
//           !videoPath.startsWith(downloadFolder)) {
//         keysToDelete.add(entry.key as int);
//       }
//     }
//
//     for (final key in keysToDelete) {
//       await videoBox.delete(key);
//       print('Deleted video removed from device: $key');
//     }
//
//     print('Total videos in Hive after sync: ${videoBox.length}');
//   } catch (e) {
//     print('Error syncing videos: $e');
//   }
// }
//
//
//
//
// // Video & Section helpers
// Future<void> addVideo(VideoModel video) async {
//   await videoBox.add(video);
// }
//
// Future<void> deleteVideo(int key) async {
//   await videoBox.delete(key);
//   for (var section in sectionBox.values) {
//     section.videos.removeWhere((video) => video.key == key);
//     await section.save();
//   }
// }
//
// Future<int> addSection(String name) async {
//   final newSection = Section(
//     name: name,
//     videos: HiveList(videoBox),
//   );
//   return await sectionBox.add(newSection); // return the key
// }
//
//
// Future<void> removeSection(int key) async {
//   await sectionBox.delete(key);
// }
//
// Future<void> addVideoToSection(int sectionKey, VideoModel video) async {
//   final section = sectionBox.get(sectionKey);
//   if (section != null) {
//     if (!section.videos.contains(video)) {
//       section.videos.add(video);
//       await section.save();
//     }
//   }
// }
//
// Future<void> removeVideoFromSection(int sectionKey, VideoModel video) async {
//   final section = sectionBox.get(sectionKey);
//   if (section != null) {
//     section.videos.removeWhere((v) => v.key == video.key);
//     await section.save();
//   }
// }
//
// // Toggle app theme
// Timer? _saveTimer;
//
// void toggleTheme() {
//   themeNotifier.value =
//   themeNotifier.value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
//
//   _saveTimer?.cancel();
//   _saveTimer = Timer(const Duration(milliseconds: 300), () {
//     settingsBox.put('themeMode', themeNotifier.value.index);
//   });
// }
//
//
// ThemeData buildAppTheme(ThemeMode mode) {
//   if (mode == ThemeMode.dark) {
//     return ThemeData.dark().copyWith(
//       // Body background
//       // menus/drawers
//
//       // Keep your original AppBar
//       appBarTheme: const AppBarTheme(
//         backgroundColor: Color(0xFF0D47A1),
//         foregroundColor: Colors.white,
//       ),
//
//       // Keep your original BottomNavigationBar
//       bottomNavigationBarTheme: const BottomNavigationBarThemeData(
//         backgroundColor: Color(0xFF0D47A1),
//
//       ),
//     );
//   } else {
//     return ThemeData.light().copyWith(
//       // Body background
//
//       // Keep your original AppBar
//       appBarTheme: AppBarTheme(
//         backgroundColor: Colors.lightBlue.shade600,
//         foregroundColor: Colors.white,
//       ),
//
//       // Keep your original BottomNavigationBar
//       bottomNavigationBarTheme: BottomNavigationBarThemeData(
//         backgroundColor: Colors.lightBlue.shade600,
//
//       ),
//     );
//   }
// }
// Color metallicBackground(BuildContext context) {
//   return Theme.of(context).brightness == Brightness.dark
//       ? Color(0xFF1B262C)
//       : Color(0xFFEFF3F6);
// }
//
// Color ic(BuildContext context) {
//   return Theme.of(context).brightness == Brightness.dark
//       ? Colors.white
//       : Colors.black;
// }
//
