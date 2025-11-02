import 'package:flutter/material.dart';
import 'song_list_screen.dart';

void main() {
  runApp(const MusicApp());
}

class MusicApp extends StatelessWidget {
  const MusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: SongListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}