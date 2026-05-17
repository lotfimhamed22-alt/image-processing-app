import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class NeighborhoodScreen extends StatefulWidget {
  const NeighborhoodScreen({super.key});

  @override
  State<NeighborhoodScreen> createState() => _NeighborhoodScreenState();
}

class _NeighborhoodScreenState extends State<NeighborhoodScreen> {
  String operation = "Average Filter";

  Uint8List? resultImage;

  Future<void> applyFilter() async {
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
          case "Average Filter":
            newValue = neighbors.reduce((a, b) => a + b) ~/ 9;

            break;

          case "Maximum":
            newValue = neighbors.reduce((a, b) => a > b ? a : b);

            break;

          case "Minimum":
            newValue = neighbors.reduce((a, b) => a < b ? a : b);

            break;

          case "Median":
            neighbors.sort();

            newValue = neighbors[4];

            break;

          case "Mode":
            Map<int, int> count = {};

            for (int value in neighbors) {
              count[value] = (count[value] ?? 0) + 1;
            }

            int maxCount = 0;

            int mode = 0;

            count.forEach((key, value) {
              if (value > maxCount) {
                maxCount = value;

                mode = key;
              }
            });

            newValue = mode;

            break;

          case "Laplacian Filter":
            final kernel = [0, -1, 0, -1, 4, -1, 0, -1, 0];

            int sum = 0;

            for (int i = 0; i < 9; i++) {
              sum += neighbors[i] * kernel[i];
            }

            newValue = sum.clamp(0, 255);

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
      appBar: AppBar(title: const Text("Neighborhood Processing")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            DropdownButton<String>(
              value: operation,

              items: const [
                DropdownMenuItem(
                  value: "Average Filter",
                  child: Text("Average Filter"),
                ),

                DropdownMenuItem(
                  value: "Laplacian Filter",
                  child: Text("Laplacian Filter"),
                ),

                DropdownMenuItem(value: "Maximum", child: Text("Maximum")),

                DropdownMenuItem(value: "Minimum", child: Text("Minimum")),

                DropdownMenuItem(value: "Median", child: Text("Median")),

                DropdownMenuItem(value: "Mode", child: Text("Mode")),
              ],

              onChanged: (value) {
                setState(() {
                  operation = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            ElevatedButton(onPressed: applyFilter, child: const Text("Apply")),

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
