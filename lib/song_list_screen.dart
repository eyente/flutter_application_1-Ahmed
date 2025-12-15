import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'song.dart';
import 'player_screen.dart';

class SongListScreen extends StatefulWidget {
  const SongListScreen({super.key});

  @override
  State<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends State<SongListScreen> {
  bool _isPicking = false;
  String? _error;

  List<Song> _songs = [];

  String _displayNameFromStorageName(String storageName) {
    final index = storageName.indexOf('_');
    if (index == -1) return storageName; // falls kein '_' vorhanden ist
    return storageName.substring(index + 1); // alles nach dem ersten '_'
  }

  @override
  void initState() {
    super.initState();
    _loadSongsFromStorage();
  }

  Future<void> _loadSongsFromStorage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _error = "Kein Benutzer eingeloggt.";
      });
      return;
    }

    try {
      setState(() {
        _error = null;
      });

      final ref = FirebaseStorage.instance.ref().child(
        'users/${user.uid}/songs',
      );

      final listResult = await ref.listAll();

      final List<Song> loaded = [];

      for (final item in listResult.items) {
        final url = await item.getDownloadURL();
        final displayName = _displayNameFromStorageName(item.name);

        loaded.add(
          Song(
            name: displayName, // nur noch der „schöne“ Name
            path: item.fullPath,
            url: url,
          ),
        );
      }

      setState(() {
        _songs = loaded;
      });
    } catch (e) {
      setState(() {
        _error = "Fehler beim Laden der Songs: $e";
      });
    }
  }

  Future<void> _deleteSong(Song song) async {
    try {
      setState(() {
        _isPicking = true; // einfach als "busy"-Flag nutzen
        _error = null;
      });

      // Referenz auf die Datei im Storage
      final ref = FirebaseStorage.instance.ref(song.path);

      // Datei im Cloud Storage löschen
      await ref.delete();

      // Song aus der lokalen Liste entfernen
      setState(() {
        _songs.removeWhere((s) => s.path == song.path);
      });
    } catch (e) {
      setState(() {
        _error = "Fehler beim Löschen: $e";
      });
      print("Fehler beim Löschen: $e");
    } finally {
      setState(() {
        _isPicking = false;
      });
    }
  }

  Future<void> _pickSong() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _error = "Kein Benutzer eingeloggt.";
      });
      return;
    }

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
        return; // User hat abgebrochen
      }

      final file = result.files.single;
      final path = file.path!;

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('users')
          .child(user.uid)
          .child('songs')
          .child('${DateTime.now().millisecondsSinceEpoch}_${file.name}');

      final snap = await storageRef.putFile(File(path));

      final url = await snap.ref.getDownloadURL();

      setState(() {
        _songs.insert(
          0,
          Song(name: file.name, path: snap.ref.fullPath, url: url),
        );
      });
    } catch (e) {
      setState(() {
        _error = "Fehler beim Hochladen: $e";
      });
    } finally {
      setState(() {
        _isPicking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                child: _songs.isEmpty
                    ? const Center(
                        child: Text(
                          "Noch keine Songs hochgeladen.",
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _songs.length,
                        itemBuilder: (context, index) {
                          final song = _songs[index];
                          return ListTile(
                            leading: const Icon(
                              Icons.music_note,
                              color: Colors.white,
                            ),
                            title: Text(
                              song.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PlayerScreen(song: song),
                                ),
                              );
                            },
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                              onPressed: () async {
                                final confirm =
                                    await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text("Song löschen?"),
                                        content: Text(
                                          'Willst du "${song.name}" wirklich löschen?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text("Abbrechen"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text("Löschen"),
                                          ),
                                        ],
                                      ),
                                    ) ??
                                    false;

                                if (confirm) {
                                  _deleteSong(song);
                                }
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isPicking ? null : _pickSong,
        child: const Icon(Icons.upload),
      ),
    );
  }
}
