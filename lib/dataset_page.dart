import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'camera_page.dart';

class DatasetPage extends StatefulWidget {
  const DatasetPage({super.key});

  @override
  State<DatasetPage> createState() => _DatasetPageState();
}

class _DatasetPageState extends State<DatasetPage> {
  String savedName = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Dataset Wajah")),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              savedName.isEmpty ? "Belum ada dataset" : "Dataset: $savedName",
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CameraPage()),
                );

                if (result != null) {
                  setState(() {
                    savedName = "Wajah berhasil disimpan";
                  });
                }
              },
              child: const Text("Ambil Dataset"),
            ),
          ],
        ),
      ),
    );
  }
}
