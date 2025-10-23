import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackgroundService {
  Future<void> loadPreferences(
      Function(Color, File?) onLoaded,
      ) async {
    final prefs = await SharedPreferences.getInstance();
    Color bgColor = Colors.black;
    File? bgImage;

    int? colorValue = prefs.getInt('backgroundColor');
    if (colorValue != null) bgColor = Color(colorValue);

    String? path = prefs.getString('backgroundLocalPath');
    if (path != null && File(path).existsSync()) bgImage = File(path);

    onLoaded(bgColor, bgImage);
  }

  Future<void> saveColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('backgroundColor', color.value);
  }

  Future<void> saveBackgroundImage(File file) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('backgroundLocalPath', file.path);
  }
}
