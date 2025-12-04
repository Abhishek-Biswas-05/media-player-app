import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:media_player/splash.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

import 'global.dart';
import 'hom.dart';
import 'all.dart';
import 'youtube.dart';
import 'permissionhandler.dart'; // 👈 Import the separate permission logic

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: currentTheme,       // ← this line sets the app theme
          theme: buildAppTheme(ThemeMode.light),   // custom light theme
          darkTheme: buildAppTheme(ThemeMode.dark), // custom dark theme
          home: SplashScreen(),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  int _currentIndex = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkAndHandlePermissions(context); // 👈 Call from separate handler
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkAndHandlePermissions(context); // 👈 Again, cleanly reused
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          YouTubeSearchPage(),
          ToHome(),
          VideoListPage(),
        ],
      ),

      bottomNavigationBar: SalomonBottomBar(// important!
        backgroundColor: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
        selectedItemColor: Theme.of(context).bottomNavigationBarTheme.selectedItemColor,
        unselectedItemColor: Theme.of(context).bottomNavigationBarTheme.unselectedItemColor,
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          SalomonBottomBarItem(
            icon: Icon(FontAwesomeIcons.youtube),
            title: Text("Youtube"),
            selectedColor: Colors.red,
          ),

          SalomonBottomBarItem(
            icon: Icon(Icons.home_outlined),
            title: Text("Home"),
            selectedColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.lightGreenAccent // if dark theme → light color for contrast
                : Colors.black,  // if light theme → darker blue for contrast
          ),

          SalomonBottomBarItem(
            icon: Icon(Icons.video_collection_outlined),
            title: Text("Search"),
            selectedColor: Colors.deepOrange,
          ),
        ],
      ),
    );
  }
}
