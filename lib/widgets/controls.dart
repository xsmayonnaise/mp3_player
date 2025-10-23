import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class Controls extends StatelessWidget {
  final AudioPlayer player;
  final VoidCallback onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;

  const Controls({
    super.key,
    required this.player,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaying = player.playing;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
            icon: const Icon(Icons.skip_previous_outlined),
            iconSize: 60,
            color: Colors.brown.shade400,
            onPressed: onPrevious),
        const SizedBox(width: 20),
        IconButton(
            icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow_outlined),
            iconSize: 80,
            color: Colors.brown.shade400,
            onPressed: onPlayPause),
        const SizedBox(width: 20),
        IconButton(
            icon: const Icon(Icons.skip_next_outlined),
            iconSize: 60,
            color: Colors.brown.shade400,
            onPressed: onNext),
      ],
    );
  }
}
