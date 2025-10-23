import 'package:flutter/material.dart';

class SongName extends StatelessWidget {
  final String name;
  final String? artist;
  final TextStyle? textStyle;

  const SongName({
    super.key,
    required this.name,
    this.artist,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          style: textStyle,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        if (artist != null)
          Text(
            artist!,
            style: textStyle?.copyWith(
              fontSize: (textStyle?.fontSize ?? 16) * 0.7,
              color: Colors.grey[300],
              fontStyle: FontStyle.italic,
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
