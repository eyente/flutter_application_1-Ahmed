import 'package:flutter/material.dart';
import 'song.dart';
import 'player_screen.dart';

class SongListScreen extends StatelessWidget {
  const SongListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      appBar: AppBar(flexibleSpace: Image.asset("Future-I-Never-Liked-You-2022.webp", fit: BoxFit.cover,),
        title: const Text("Meine Musik", style: TextStyle(color: Colors.white),), backgroundColor: const Color.fromARGB(0, 255, 254, 254)),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                "Future-I-Never-Liked-You-2022.webp",
                fit: BoxFit.cover,
              ),
            ),

            ListView.builder(
              itemCount: dummySongs.length,
              itemBuilder: (context, index) {
                final song = dummySongs[index];
                return ListTile(
                  title: Text(song.title, style: TextStyle(color: Colors.white)),
                  subtitle: Text(song.artist, style: TextStyle(color: Colors.white70)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlayerScreen(song: song),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
    );
  }
}