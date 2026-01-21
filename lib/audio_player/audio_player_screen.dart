import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    player.setUrl('https://dl.espressif.com/dl/audio/ff-16b-2c-44100hz.mp3');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audio Player')),
      body: Center(
        child: StreamBuilder<PlayerState>(
          stream: player.playerStateStream,
          builder: (context, snapshot) {
            final playerState = snapshot.data;
            final processingState = playerState?.processingState;
            final playing = playerState?.playing;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                StreamBuilder<SequenceState?>(
                  stream: player.sequenceStateStream,
                  builder: (context, snapshot) {
                    final sequenceState = snapshot.data;
                    final currentItem = sequenceState?.currentSource;
                    final trackTitle = currentItem?.tag;
                    return Text(
                      trackTitle != null
                          ? 'Now Playing: $trackTitle'
                          : 'No track selected',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    );
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous),
                      iconSize: 64.0,
                      onPressed: player.hasPrevious
                          ? player.seekToPrevious
                          : null,
                    ),
                    if (processingState == ProcessingState.loading ||
                        processingState == ProcessingState.buffering)
                      Container(
                        margin: const EdgeInsets.all(8.0),
                        width: 64.0,
                        height: 64.0,
                        child: const CircularProgressIndicator(),
                      )
                    else if (playing != true)
                      IconButton(
                        icon: const Icon(Icons.play_arrow),
                        iconSize: 64.0,
                        onPressed: player.play,
                      )
                    else if (processingState != ProcessingState.completed)
                      IconButton(
                        icon: const Icon(Icons.pause),
                        iconSize: 64.0,
                        onPressed: player.pause,
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.replay),
                        iconSize: 64.0,
                        onPressed: () => player.seek(
                          Duration.zero,
                          index: player.effectiveIndices?.first,
                        ),
                      ),
                    IconButton(
                      icon: const Icon(Icons.skip_next),
                      iconSize: 64.0,
                      onPressed: player.hasNext ? player.seekToNext : null,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                StreamBuilder<Duration?>(
                  stream: player.positionStream,
                  builder: (context, snapshot) {
                    final position = snapshot.data ?? Duration.zero;
                    final duration = player.duration ?? Duration.zero;
                    return Slider(
                      min: 0.0,
                      max: duration.inMilliseconds.toDouble(),
                      value: position.inMilliseconds.toDouble().clamp(
                        0.0,
                        duration.inMilliseconds.toDouble(),
                      ),
                      onChanged: (value) {
                        player.seek(Duration(milliseconds: value.toInt()));
                      },
                    );
                  },
                ),
                StreamBuilder<Duration?>(
                  stream: player.durationStream,
                  builder: (context, snapshot) {
                    final duration = snapshot.data ?? Duration.zero;
                    return Text(
                      'Total: ${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}',
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
