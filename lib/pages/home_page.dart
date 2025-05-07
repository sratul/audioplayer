import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    WidgetsFlutterBinding.ensureInitialized();
    _setupAudioPlayer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }

  Future<void> _setupAudioPlayer() async {
    _player.playbackEventStream.listen(
      (event) {},
      onError: (Object e, StackTrace stacktrace) {
        print("A stream error occured: $e");
      },
    );
    try {
      _player.setAudioSource(AudioSource.uri(uri));
    } catch (e) {
      print("Error loading the audio source: $e");
    }
  }
}
