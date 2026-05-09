import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraPage extends StatefulWidget {
  final bool isRecognition;

  const CameraPage({super.key, this.isRecognition = false});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? controller;

  List<Face> faces = [];

  final faceDetector = FaceDetector(
    options: FaceDetectorOptions(enableContours: true, enableLandmarks: true),
  );

  bool isDetecting = false;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    var status = await Permission.camera.request();

    if (!status.isGranted) {
      print("Izin kamera ditolak");
      return;
    }

    final cameras = await availableCameras();

    if (cameras.isEmpty) {
      print("Tidak ada kamera");
      return;
    }

    controller = CameraController(
      cameras[0],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controller!.initialize();

    controller!.startImageStream((CameraImage image) async {
      if (!isDetecting) {
        isDetecting = true;

        await processCameraImage(image);

        await Future.delayed(const Duration(milliseconds: 300));

        isDetecting = false;
      }
    });

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> processCameraImage(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();

      for (Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }

      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation90deg,
          format: InputImageFormat.yuv420,
          bytesPerRow: image.planes.first.bytesPerRow,
        ),
      );

      final detectedFaces = await faceDetector.processImage(inputImage);

      if (mounted) {
        setState(() {
          faces = detectedFaces;
        });
      }

      print("Jumlah wajah: ${faces.length}");
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final size = MediaQuery.of(context).size;

    final previewSize = controller!.value.previewSize!;

    final scaleX = size.width / previewSize.height;

    final scaleY = size.height / previewSize.width;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isRecognition ? "Face Recognition" : "Dataset Wajah",
        ),
      ),

      body: Stack(
        children: [
          CameraPreview(controller!),

          ...faces.map((face) {
            return Positioned(
              left: face.boundingBox.left * scaleX,

              top: face.boundingBox.top * scaleY,

              width: face.boundingBox.width * scaleX,

              height: face.boundingBox.height * scaleY,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // 🔥 nama muncul hanya di mode recognition
                  if (widget.isRecognition)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),

                      color: Colors.red,

                      child: const Text(
                        "ummi",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  // 🔥 bounding box
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),

      floatingActionButton: widget.isRecognition
          ? null
          : FloatingActionButton(
              onPressed: () {
                if (faces.isNotEmpty) {
                  print("Dataset wajah berhasil diambil");
                } else {
                  print("Tidak ada wajah terdeteksi");
                }
              },

              child: const Icon(Icons.camera),
            ),
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    faceDetector.close();
    super.dispose();
  }
}
