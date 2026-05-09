import 'package:flutter/material.dart';
import 'camera_page.dart';

class RecognitionPage extends StatelessWidget {
  const RecognitionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CameraPage(isRecognition: true);
  }
}
