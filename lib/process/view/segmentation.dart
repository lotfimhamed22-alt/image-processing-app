import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class SegmentationScreen extends StatefulWidget {
  const SegmentationScreen({super.key});

  @override
  State<SegmentationScreen> createState() => _SegmentationScreenState();
}

class _SegmentationScreenState extends State<SegmentationScreen> {
  String operation = "Basic Global Threshold";

  Uint8List? resultImage;

  Future<void> applySegmentation() async {
    final bytes = await rootBundle.load("assets/images/Dod.jpg");

    final imageBytes = bytes.buffer.asUint8List();

    img.Image? original = img.decodeImage(imageBytes);

    if (original == null) return;

    original = img.grayscale(original);

    final image = img.Image.from(original);

    int globalThreshold = 128;

    if (operation == "Automatic Threshold") {
      int sum = 0;

      for (final pixel in original) {
        sum += pixel.r.toInt();
      }

      globalThreshold = sum ~/ (original.width * original.height);
    }

    for (int y = 0; y < original.height; y++) {
      for (int x = 0; x < original.width; x++) {
        final pixel = original.getPixel(x, y);

        int gray = pixel.r.toInt();

        int threshold = globalThreshold;

        if (operation == "Adaptive Threshold") {
          List<int> neighbors = [];

          for (int j = -1; j <= 1; j++) {
            for (int i = -1; i <= 1; i++) {
              int nx = (x + i).clamp(0, original.width - 1);

              int ny = (y + j).clamp(0, original.height - 1);

              neighbors.add(original.getPixel(nx, ny).r.toInt());
            }
          }

          threshold = neighbors.reduce((a, b) => a + b) ~/ 9;
        }

        int newValue = gray >= threshold ? 255 : 0;

        image.setPixelRgb(x, y, newValue, newValue, newValue);
      }
    }

    final output = Uint8List.fromList(img.encodeJpg(image));

    setState(() {
      resultImage = output;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Segmentation")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            DropdownButton<String>(
              value: operation,

              items: const [
                DropdownMenuItem(
                  value: "Basic Global Threshold",
                  child: Text("Basic Global"),
                ),

                DropdownMenuItem(
                  value: "Automatic Threshold",
                  child: Text("Automatic"),
                ),

                DropdownMenuItem(
                  value: "Adaptive Threshold",
                  child: Text("Adaptive"),
                ),
              ],

              onChanged: (value) {
                setState(() {
                  operation = value!;
                });
              },
            ),

            ElevatedButton(
              onPressed: applySegmentation,

              child: const Text("Apply"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Row(
                children: [
                  Expanded(child: Image.asset("assets/images/Dod.jpg")),

                  const SizedBox(width: 10),

                  Expanded(
                    child: resultImage == null
                        ? Image.asset("assets/images/Dod.jpg")
                        : Image.memory(resultImage!),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
