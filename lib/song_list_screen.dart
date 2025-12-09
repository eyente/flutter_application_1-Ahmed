import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'song.dart';
import 'player_screen.dart';

class SongListScreen extends StatefulWidget {
  const SongListScreen({super.key});

  @override
  State<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends State<SongListScreen> {
  // Neue Liste: lokal ausgewählte Dateien
  final List<PlatformFile> _localSongs = [];
  bool _isPicking = false;
  String? _error;

  Future<void> _pickSong() async {
    try {
      setState(() {
        _isPicking = true;
        _error = null;
      });

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'mp4', 'm4a', 'wav'],
      );

      if (result == null || result.files.single.path == null) {
        // User hat abgebrochen
        return;
      }

      setState(() {
        _localSongs.insert(0, result.files.single);
      });

      print("Lokaler Song hinzugefügt: ${result.files.single.name}");
    } catch (e) {
      setState(() {
        _error = "Fehler beim Auswählen der Datei: $e";
      });
    } finally {
      setState(() {
        _isPicking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // lokale Songs + deine bisherigen Dummy-Songs
    final totalCount = _localSongs.length + dummySongs.length;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Image.asset(
          "assets/Future-I-Never-Liked-You-2022.webp",
          fit: BoxFit.cover,
        ),
        title: const Text("Meine Musik", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(0, 255, 255, 255),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/Future-I-Never-Liked-You-2022.webp",
              fit: BoxFit.cover,
            ),
          ),
          Column(
            children: [
              if (_isPicking) const LinearProgressIndicator(),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: totalCount,
                  itemBuilder: (context, index) {
                    // 1. zuerst lokal ausgewählte Songs
                    if (index < _localSongs.length) {
                      final file = _localSongs[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.music_note,
                          color: Colors.white,
                        ),
                        title: Text(
                          file.name,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: const Text(
                          "Lokale Datei",
                          style: TextStyle(color: Colors.white70),
                        ),
                        onTap: () {
                          // TODO: später Player für lokale Dateien
                        },
                      );
                    }

                    // 2. danach deine bisherigen Dummy-Songs
                    final song = dummySongs[index - _localSongs.length];
                    return ListTile(
                      title: Text(
                        song.title,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        song.artist,
                        style: const TextStyle(color: Colors.white70),
                      ),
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
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickSong,
        child: const Icon(Icons.upload),
      ),
    );
  }
}
