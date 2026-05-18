import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class MorphologyScreen extends StatefulWidget {
  const MorphologyScreen({super.key});

  @override
  State<MorphologyScreen> createState() => _MorphologyScreenState();
}

class _MorphologyScreenState extends State<MorphologyScreen> {
  String operation = "Dilation";

  Uint8List? resultImage;

  Future<void> applyMorphology() async {
    final bytes = await rootBundle.load("assets/images/Dod.jpg");

    final imageBytes = bytes.buffer.asUint8List();

    img.Image? original = img.decodeImage(imageBytes);

    if (original == null) return;

    original = img.grayscale(original);

    final binary = _convertToBinary(original);

    final result = img.Image.from(binary);

    for (int y = 1; y < binary.height - 1; y++) {
      for (int x = 1; x < binary.width - 1; x++) {
        final neighbors = _getNeighbors(binary, x, y);

        final dilated = neighbors.contains(255) ? 255 : 0;

        final eroded = neighbors.every((v) => v == 255) ? 255 : 0;

        int value = 0;

        switch (operation) {
          case "Dilation":
            value = dilated;

            break;

          case "Erosion":
            value = eroded;

            break;

          case "Opening":
            value = eroded;

            break;

          case "Internal Boundary":
            final center = binary.getPixel(x, y).r.toInt();

            value = (center - eroded).clamp(0, 255);

            break;

          case "External Boundary":
            final center = binary.getPixel(x, y).r.toInt();

            value = (dilated - center).clamp(0, 255);

            break;

          case "Morphological Gradient":
            value = (dilated - eroded).clamp(0, 255);

            break;
        }

        result.setPixelRgb(x, y, value, value, value);
      }
    }

    final output = Uint8List.fromList(img.encodeJpg(result));

    setState(() {
      resultImage = output;
    });
  }

  img.Image _convertToBinary(img.Image image) {
    final binary = img.Image.from(image);

    for (int y = 0; y < binary.height; y++) {
      for (int x = 0; x < binary.width; x++) {
        final gray = binary.getPixel(x, y).r.toInt();

        final value = gray > 128 ? 255 : 0;

        binary.setPixelRgb(x, y, value, value, value);
      }
    }

    return binary;
  }

  List<int> _getNeighbors(img.Image image, int x, int y) {
    List<int> values = [];

    for (int j = -1; j <= 1; j++) {
      for (int i = -1; i <= 1; i++) {
        final pixel = image.getPixel(x + i, y + j);

        values.add(pixel.r.toInt());
      }
    }

    return values;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Morphology")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            DropdownButton<String>(
              value: operation,

              items: const [
                DropdownMenuItem(value: "Dilation", child: Text("Dilation")),

                DropdownMenuItem(value: "Erosion", child: Text("Erosion")),

                DropdownMenuItem(value: "Opening", child: Text("Opening")),

                DropdownMenuItem(
                  value: "Internal Boundary",
                  child: Text("Internal Boundary"),
                ),

                DropdownMenuItem(
                  value: "External Boundary",
                  child: Text("External Boundary"),
                ),

                DropdownMenuItem(
                  value: "Morphological Gradient",
                  child: Text("Morphological Gradient"),
                ),
              ],

              onChanged: (value) {
                setState(() {
                  operation = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: applyMorphology,

              child: const Text("Apply"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Image.asset(
                      "assets/images/Dod.jpg",
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: resultImage == null
                        ? Image.asset(
                            "assets/images/Dod.jpg",
                            fit: BoxFit.contain,
                          )
                        : Image.memory(resultImage!, fit: BoxFit.contain),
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
