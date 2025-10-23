import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class ProgressBar extends StatelessWidget {
  final AudioPlayer player;
  final String Function(Duration) formatDuration;

  const ProgressBar({super.key, required this.player, required this.formatDuration});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: player.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final total = player.duration ?? Duration.zero;

        return Column(
          children: [
            Slider(
              value: position.inMilliseconds.clamp(0, total.inMilliseconds).toDouble(),
              min: 0,
              max: total.inMilliseconds > 0 ? total.inMilliseconds.toDouble() : 1,
              onChanged: (value) => player.seek(Duration(milliseconds: value.toInt())),
              activeColor: Colors.yellow.shade600,
              inactiveColor: Colors.white30,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDuration(position), style: TextStyle(color: Colors.amber.shade200)),
                Text(formatDuration(total), style: TextStyle(color: Colors.amber.shade200)),
              ],
            ),
          ],
        );
      },
    );
  }
}

