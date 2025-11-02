class Song {
  final String title;
  final String artist;
  final String filePath; // später: URL oder asset

  Song({required this.title, required this.artist, required this.filePath});
}

List<Song> dummySongs = [
  Song(title: "PUFFIN ON ZOOTIEZ", artist: "FUTURE", filePath: "assets/song1.mp3"),
  Song(title: "PAKISTAN", artist: "D BLOCK-EUROPE, YOUNG ADZ", filePath: "assets/song2.mp3"),
  Song(title: "LEBANESE FREESTYLE", artist: "Lkay80m", filePath: "assets/song3.mp3")
];