import 'package:flutter/material.dart';
import 'dataset_page.dart';
import 'recognition_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Face Recognition App")),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DatasetPage()),
                );
              },
              child: const Text("Dataset Wajah"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RecognitionPage()),
                );
              },
              child: const Text("Face Recognition"),
            ),
          ],
        ),
      ),
    );
  }
}
