import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import 'song.dart';

class PlayerScreen extends StatefulWidget {
  final Song song;

  const PlayerScreen({super.key, required this.song});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late AudioPlayer _player;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _init();
  }

  Future<void> _init() async {
    try {
      // Firebase-Storage-Download-URL laden
      await _player.setUrl(widget.song.url);
    } catch (e) {
      setState(() {
        _error = "Fehler beim Laden des Songs: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.song.name)),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : _error != null
            ? Text(_error!, style: const TextStyle(color: Colors.red))
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.song.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.song.path,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  // Play/Pause-Button
                  StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder: (context, snapshot) {
                      final state = snapshot.data;
                      final playing = state?.playing ?? false;

                      // während des Pufferns / Ladens
                      if (state?.processingState == ProcessingState.loading ||
                          state?.processingState == ProcessingState.buffering) {
                        return const CircularProgressIndicator();
                      }

                      return IconButton(
                        iconSize: 72,
                        icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                        onPressed: playing ? _player.pause : _player.play,
                      );
                    },
                  ),
                ],
              ),
      ),
    );
  }
}
