import 'package:flutter/material.dart';
import 'global.dart';

// Import your pages
import 'main.dart';     // contains MyHomePage
import 'library.dart';  // contains Library
import 'download.dart';
import 'pfp.dart'; // contains Download

class Mydrawer extends StatelessWidget {
  const Mydrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // ✅ Drawer Header (follows AppBar theme)
            Container(
              padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 16),
              color: Theme.of(context).appBarTheme.backgroundColor ??
                  Theme.of(context).colorScheme.primary,
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundImage: AssetImage("assets/images/logo.jpg"), // add in pubspec.yaml
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "A Media Player",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).appBarTheme.foregroundColor ??
                          Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 30, weight: 800),
                    color: Theme.of(context).appBarTheme.foregroundColor ??
                        Theme.of(context).colorScheme.onPrimary,
                    onPressed: () {
                      Navigator.of(context).pop(); // close drawer
                    },
                  ),
                ],
              ),
            ),

            // ✅ Header placeholder
            buildHeader(context),

            // ✅ Menu items
            buildMenuItems(context),
          ],
        ),
      ),
    );
  }

  Widget buildHeader(BuildContext context) {
    return YouTubeUserHeader(
      accessToken: '327105386252-9u0uub6ufrl09bect34hcg4fqcvh2f39.apps.googleusercontent.com', // pass actual token here
    );
  }

  Widget buildMenuItems(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.home),
          title: const Text("Home"),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MyHomePage()),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.video_library),
          title: const Text("Library"),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LibraryPage()),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.download),
          title: const Text("Downloads"),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Download()),
            );
          },
        ),
        const Divider(),
        ValueListenableBuilder<ThemeMode>(
          valueListenable: themeNotifier,
          builder: (context, currentTheme, _) {
            final isDark = currentTheme == ThemeMode.dark;
            return ListTile(
              leading: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              title: Text(isDark ? "Switch to Light Theme" : "Switch to Dark Theme"),
              onTap: () {
                toggleTheme();
              },
            );
          },
        ),
      ],
    );
  }
}

