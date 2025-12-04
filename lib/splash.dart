import 'package:flutter/material.dart';
import 'main.dart'; // Import your main file for MyHomePage
import 'global.dart';
import 'permissionhandler.dart'; // Your permission handling logic

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _initializeApp(); // Start initialization as soon as SplashScreen is built
  }

  Future<void> _initializeApp() async {
    try {
      // 1️⃣ Initialize Hive (async, non-blocking)
      await initHive();

      // 2️⃣ Check permissions
      await checkAndHandlePermissions(context);

      // 3️⃣ Optional: show splash for at least 2 seconds
      await Future.delayed(const Duration(seconds: 2));

      // 4️⃣ Navigate to MyHomePage once initialization is done
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MyHomePage()),
      );
    } catch (e) {
      debugPrint("Initialization error: $e");
      // Optional: show an error message or retry button here
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.lightBlue.shade600, // background color
        child: Center(
          child: ClipOval(
            child: SizedBox(
              width: 250,
              height: 250,
              child: Image.asset(
                "assets/images/logo.jpg",
                fit: BoxFit.cover, // ensures image fills the circle
              ),
            ),
          ),
        ),
      ),
    );
  }
}
