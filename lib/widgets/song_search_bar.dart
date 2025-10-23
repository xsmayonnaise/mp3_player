import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SongSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;

  const SongSearchBar({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: GoogleFonts.montserrat(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search songs...',
          hintStyle: GoogleFonts.montserrat(color: Colors.white54),
          filled: true,
          fillColor: Colors.black54,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          prefixIcon: const Icon(Icons.search, color: Colors.white),
        ),
      ),
    );
  }
}
