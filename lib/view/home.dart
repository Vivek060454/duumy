import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:file_picker/file_picker.dart';
import '../model/song_model.dart';
import '../service/appwrite_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AppwriteService _service = AppwriteService();
  final AudioPlayer _player = AudioPlayer();
  final TextEditingController _searchController = TextEditingController();

  List<SongModel> songs = [];
  List<SongModel> filteredSongs = [];
  bool isLoading = false;

  int currentSongIndex = 0;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterSongs);
    fetchSongs();

    _player.positionStream.listen((position) {
      setState(() => currentPosition = position);
    });

    _player.durationStream.listen((duration) {
      setState(() => totalDuration = duration ?? Duration.zero);
    });

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        playNext();
      }
      setState(() {
        isPlaying = state.playing;
      });
    });
  }

  Future<void> fetchSongs() async {
    setState(() => isLoading = true);
    songs = await _service.getSongs();
    filteredSongs = List.from(songs);
    setState(() => isLoading = false);
  }

  void _filterSongs() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredSongs = songs
          .where((song) => (song.fileId ?? '').toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: true,
    );

    if (result != null) {
      final files = result.files;

      setState(() => isLoading = true);

      for (var file in files) {
        if (file.bytes != null) {
          await _service.uploadSong(file.name, file.bytes!);
        }
      }

      await fetchSongs();
    }
  }

  void playSong(SongModel song) async {
    final index = filteredSongs.indexOf(song);
    if (index != -1) {
      currentSongIndex = index;
    }

    final url = _service.getFileUrl(song.fileId ?? "");
    await _player.setUrl(url);
    _player.play();
  }

  void togglePlayPause() {
    if (_player.playing) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  void playNext() {
    if (currentSongIndex < filteredSongs.length - 1) {
      currentSongIndex++;
      playSong(filteredSongs[currentSongIndex]);
    }
  }

  void playPrevious() {
    if (currentSongIndex > 0) {
      currentSongIndex--;
      playSong(filteredSongs[currentSongIndex]);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🎵 Flutter Songs')),
      floatingActionButton: FloatingActionButton(
        onPressed: pickAndUpload,
        child: const Icon(Icons.upload),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search songs...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredSongs.isEmpty
                ? const Center(child: Text("🎧 No songs available."))
                : ListView.builder(
              itemCount: filteredSongs.length,
              itemBuilder: (context, index) {
                final song = filteredSongs[index];
                return ListTile(
                  title: Text(song.name ?? ""),
                  trailing: IconButton(
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => playSong(song),
                  ),
                );
              },
            ),
          ),
          if (filteredSongs.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Text(
                    "Now Playing: ${filteredSongs[currentSongIndex].name ?? ''}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: currentPosition.inSeconds.toDouble(),
                    max: totalDuration.inSeconds.toDouble() > 0
                        ? totalDuration.inSeconds.toDouble()
                        : 1,
                    onChanged: (value) {
                      _player.seek(Duration(seconds: value.toInt()));
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_formatDuration(currentPosition)),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.skip_previous),
                        onPressed: playPrevious,
                      ),
                      IconButton(
                        icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                        onPressed: togglePlayPause,
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next),
                        onPressed: playNext,
                      ),
                      const SizedBox(width: 16),
                      Text(_formatDuration(totalDuration)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}
