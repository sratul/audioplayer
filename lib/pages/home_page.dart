import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

const imageLocation = "assets/images/108C908F-EB67-431D-A26E-BABE0D0C47AA.jpeg";
// const audioLocation = "assets/audio/Ultrasound.mp3";
const audioLocation = "assets/audio/8-bit-chiptune-music.mp3";
const audioLink =
    "https://orangefreesounds.com/wp-content/uploads/2025/04/8-bit-chiptune-music.mp3";

//  "https://orangefreesounds.com/wp-content/uploads/2025/04/Marimba-solo-melody.mp3"

enum AudioSourceOption { Network, Asset }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class MyColor extends WidgetStateColor {
  const MyColor() : super(_defaultColor);

  static const int _defaultColor = 0xcafefeed;
  static const int _pressedColor = 0xdeadbeef;

  @override
  Color resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.pressed)) {
      return const Color(_pressedColor);
    }
    return const Color(_defaultColor);
  }
}

class _HomePageState extends State<HomePage> {
  final _player = AudioPlayer();

  LoopMode _loopMode = LoopMode.off;

  @override
  void initState() {
    super.initState();
    WidgetsFlutterBinding.ensureInitialized();
    _setupAudioPlayer(AudioSourceOption.Asset);
  }

  // BUild function has all the UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: Text("Audio Player")),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(imageLocation, fit: BoxFit.cover),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  // _sourceSelect(),
                  _loopButton(),
                  Spacer(),
                  _playbackControlButton(),
                  Spacer(),
                  _progressBar(),
                  Row(
                    children: [
                      _controlButtons(),
                      //  _playbackControlButton(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setupAudioPlayer(AudioSourceOption option) async {
    _player.playbackEventStream.listen(
      (event) {},
      onError: (Object e, StackTrace stacktrace) {
        print("A stream error occured: $e");
      },
    );
    try {
      if (option == AudioSourceOption.Network) {
        await _player.setAudioSource(AudioSource.uri(Uri.parse(audioLink)));
      } else if (option == AudioSourceOption.Asset) {
        await _player.setAudioSource(
          AudioSource.asset(
            audioLocation,
            tag: MediaItem(id: "1", title: "Free 8 bit song"),
          ),
        );
      }
    } catch (e) {
      print("Error loading the audio source: $e");
    }
  }

  Widget _progressBar() {
    return StreamBuilder<Duration?>(
      stream: _player.positionStream,
      builder: (context, snapshot) {
        return ProgressBar(
          baseBarColor: Colors.blueGrey,
          thumbColor: const Color(0xFFF5F4F4),
          progressBarColor: Colors.amber,
          progress: snapshot.data ?? Duration.zero,
          buffered: _player.bufferedPosition,
          total: _player.duration ?? Duration.zero,
          onSeek: (duration) {
            _player.seek(duration);
          },
        );
      },
    );
  }

  Widget _playbackControlButton() {
    return StreamBuilder<PlayerState>(
      stream: _player.playerStateStream,
      builder: (context, snapshot) {
        final processingState = snapshot.data?.processingState;
        final playing = snapshot.data?.playing ?? false;

        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          return Container(
            margin: const EdgeInsets.all(8.0),
            width: 100,
            height: 100,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.orange,
              shape: BoxShape.circle,
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          );
        }
        // else
        IconData icon;
        VoidCallback? onPressed;

        if (playing != true) {
          icon = Icons.play_arrow_rounded;
          onPressed = _player.play;
        } else if (processingState != ProcessingState.completed) {
          icon = Icons.pause_rounded;
          onPressed = _player.pause;
        } else {
          icon = Icons.replay_rounded;
          onPressed = () => _player.seek(Duration.zero);
        }

        return Center(
          child: Material(
            color: Colors.orange,
            shape: const CircleBorder(),
            elevation: 4,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Container(
                width: 100,
                height: 100,
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 60),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _controlButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamBuilder(
          stream: _player.volumeStream,
          builder: (context, snapshot) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.volume_down, color: Colors.white),
                SizedBox(width: MediaQuery.of(context).size.width / 7),
                Slider(
                  padding: EdgeInsets.symmetric(horizontal: 0, vertical: 15),
                  thumbColor: const Color(0xFFF5F4F4),
                  activeColor: Colors.amber,
                  inactiveColor: Colors.blueGrey,
                  overlayColor: MyColor(),
                  min: 0.0,
                  max: 1.0,
                  value: snapshot.data ?? 1,
                  // divisions: 10,
                  onChanged: (value) async {
                    await _player.setVolume(value);
                  },
                ),
                SizedBox(width: MediaQuery.of(context).size.width / 7),
                const Icon(Icons.volume_up, color: Colors.white),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _loopButton() {
    return Row(
      children: [
        IconButton(
          onPressed: _toggleLoopMode,
          icon: Icon(_getLoopIcon()),
          iconSize: 60,
          color: _getLoopIconColor(),
        ),
      ],
    );
  }

  void _toggleLoopMode() {
    setState(() {
      switch (_loopMode) {
        case LoopMode.off:
          _loopMode = LoopMode.one;
          break;
        case LoopMode.one:
          _loopMode = LoopMode.all;
          break;
        case LoopMode.all:
          _loopMode = LoopMode.off;
          break;
      }
      _player.setLoopMode(_loopMode);
    });
  }

  IconData _getLoopIcon() {
    switch (_loopMode) {
      case LoopMode.one:
        return Icons.repeat_one;
      case LoopMode.all:
        return Icons.repeat;
      case LoopMode.off:
      default:
        return Icons.repeat;
    }
  }

  Color _getLoopIconColor() {
    switch (_loopMode) {
      case LoopMode.off:
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  // // Widget _sourceSelect() {
  // //   return Row(
  // //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  // //     children: [
  // //       MaterialButton(
  // //         color: Colors.redAccent,
  // //         child: Text("Network"),
  // //         onPressed: () => _setupAudioPlayer(AudioSourceOption.Network),
  // //       ),
  // //       MaterialButton(
  // //         color: Colors.redAccent,
  // //         child: Text("Asset"),
  // //         onPressed: () => _setupAudioPlayer(AudioSourceOption.Asset),
  // //       ),
  // //     ],
  // //   );
  // }
}
