import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class EdgeDetectionScreen extends StatefulWidget {
  const EdgeDetectionScreen({super.key});

  @override
  State<EdgeDetectionScreen> createState() => _EdgeDetectionScreenState();
}

class _EdgeDetectionScreenState extends State<EdgeDetectionScreen> {
  Uint8List? resultImage;

  Future<void> applySobel() async {
    final bytes = await rootBundle.load("assets/images/Dod.jpg");

    final imageBytes = bytes.buffer.asUint8List();

    img.Image? original = img.decodeImage(imageBytes);

    if (original == null) return;

    original = img.grayscale(original);

    final image = img.Image.from(original);

    final gxKernel = [-1, 0, 1, -2, 0, 2, -1, 0, 1];

    final gyKernel = [-1, -2, -1, 0, 0, 0, 1, 2, 1];

    for (int y = 1; y < original.height - 1; y++) {
      for (int x = 1; x < original.width - 1; x++) {
        List<int> neighbors = [];

        for (int j = -1; j <= 1; j++) {
          for (int i = -1; i <= 1; i++) {
            final pixel = original!.getPixel(x + i, y + j);

            neighbors.add(pixel.r.toInt());
          }
        }

        int gx = 0;
        int gy = 0;

        for (int i = 0; i < 9; i++) {
          gx += neighbors[i] * gxKernel[i];

          gy += neighbors[i] * gyKernel[i];
        }

        final magnitude = sqrt(gx * gx + gy * gy).clamp(0, 255).toInt();

        image.setPixelRgb(x, y, magnitude, magnitude, magnitude);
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
      appBar: AppBar(title: const Text("Sobel Edge Detection")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            ElevatedButton(
              onPressed: applySobel,

              child: const Text("Apply Sobel"),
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
