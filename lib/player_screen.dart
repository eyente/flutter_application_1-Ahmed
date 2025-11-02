import 'package:flutter/material.dart';
import 'song.dart';

class PlayerScreen extends StatelessWidget {
  final Song song;
  const PlayerScreen({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(song.title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(song.title, style: const TextStyle(fontSize: 24)),
            Text(song.artist),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                
              },
              child: const Text("Play"),
            ),
          ],
        ),
      ),
    );
  }
}