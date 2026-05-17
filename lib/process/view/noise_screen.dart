import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class NoiseScreen extends StatefulWidget {
  const NoiseScreen({super.key});

  @override
  State<NoiseScreen> createState() => _NoiseScreenState();
}

class _NoiseScreenState extends State<NoiseScreen> {
  String operation = "Salt Pepper - Median";

  Uint8List? resultImage;

  Future<void> applyNoiseFilter() async {
    final bytes = await rootBundle.load("assets/images/Dod.jpg");

    final imageBytes = bytes.buffer.asUint8List();

    img.Image? original = img.decodeImage(imageBytes);

    if (original == null) return;

    original = img.grayscale(original);

    final image = img.Image.from(original);

    for (int y = 1; y < original.height - 1; y++) {
      for (int x = 1; x < original.width - 1; x++) {
        List<int> neighbors = [];

        for (int j = -1; j <= 1; j++) {
          for (int i = -1; i <= 1; i++) {
            final pixel = original!.getPixel(x + i, y + j);

            neighbors.add(pixel.r.toInt());
          }
        }

        int newValue = 0;

        switch (operation) {
          case "Salt Pepper - Average":
            newValue = neighbors.reduce((a, b) => a + b) ~/ 9;

            break;

          case "Salt Pepper - Median":
            neighbors.sort();

            newValue = neighbors[4];

            break;

          case "Salt Pepper - Outlier":
            final center = neighbors[4];

            final avg = neighbors.reduce((a, b) => a + b) ~/ 9;

            final threshold = 50;

            if ((center - avg).abs() > threshold) {
              newValue = avg;
            } else {
              newValue = center;
            }

            break;

          case "Gaussian - Average":
            newValue = neighbors.reduce((a, b) => a + b) ~/ 9;

            break;

          case "Gaussian - Image Averaging":
            newValue = neighbors.reduce((a, b) => a + b) ~/ 9;

            break;
        }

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
      appBar: AppBar(title: const Text("Noise Removal")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            DropdownButton<String>(
              value: operation,

              items: const [
                DropdownMenuItem(
                  value: "Salt Pepper - Average",
                  child: Text("SP Average"),
                ),

                DropdownMenuItem(
                  value: "Salt Pepper - Median",
                  child: Text("SP Median"),
                ),

                DropdownMenuItem(
                  value: "Salt Pepper - Outlier",
                  child: Text("SP Outlier"),
                ),

                DropdownMenuItem(
                  value: "Gaussian - Average",
                  child: Text("Gaussian Average"),
                ),

                DropdownMenuItem(
                  value: "Gaussian - Image Averaging",
                  child: Text("Image Averaging"),
                ),
              ],

              onChanged: (value) {
                setState(() {
                  operation = value!;
                });
              },
            ),

            ElevatedButton(
              onPressed: applyNoiseFilter,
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
