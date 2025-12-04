import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class YouTubeUserHeader extends StatefulWidget {
  final String accessToken; // OAuth token for YouTube API

  const YouTubeUserHeader({super.key, required this.accessToken});

  @override
  _YouTubeUserHeaderState createState() => _YouTubeUserHeaderState();
}

class _YouTubeUserHeaderState extends State<YouTubeUserHeader> {
  String? displayName;
  String? profileUrl;

  @override
  void initState() {
    super.initState();
    fetchYouTubeProfile();
  }

  Future<void> fetchYouTubeProfile() async {
    final response = await http.get(
      Uri.parse(
          'https://www.googleapis.com/youtube/v3/channels?part=snippet&mine=true'),
      headers: {
        'Authorization': 'Bearer ${widget.accessToken}',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final snippet = data['items'][0]['snippet'];
      setState(() {
        displayName = snippet['title'];
        profileUrl = snippet['thumbnails']['default']['url'];
      });
    } else {
      print('Failed to fetch profile: ${response.body}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: profileUrl != null
            ? CircleAvatar(backgroundImage: NetworkImage(profileUrl!))
            : const CircleAvatar(child: Icon(Icons.person)),
        title: Text(displayName ?? "Guest"),
        subtitle: Text(displayName != null ? "Logged in" : "Not logged in"),
      ),
    );
  }
}
