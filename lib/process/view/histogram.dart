import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class HistogramScreen extends StatefulWidget {
  const HistogramScreen({super.key});

  @override
  State<HistogramScreen> createState() => _HistogramScreenState();
}

class _HistogramScreenState extends State<HistogramScreen> {
  String operation = "Histogram Stretching";

  Uint8List? resultImage;

  Future<void> applyHistogram() async {
    final bytes = await rootBundle.load("assets/images/Dod.jpg");

    final imageBytes = bytes.buffer.asUint8List();

    img.Image? image = img.decodeImage(imageBytes);

    if (image == null) return;

    image = img.grayscale(image);

    if (operation == "Histogram Stretching") {
      int minValue = 255;
      int maxValue = 0;

      for (final pixel in image) {
        final gray = pixel.r.toInt();

        if (gray < minValue) {
          minValue = gray;
        }

        if (gray > maxValue) {
          maxValue = gray;
        }
      }

      for (final pixel in image) {
        final gray = pixel.r.toDouble();

        final stretched = ((gray - minValue) / (maxValue - minValue) * 255)
            .clamp(0, 255)
            .toInt();

        pixel
          ..r = stretched
          ..g = stretched
          ..b = stretched;
      }
    } else {
      List<int> histogram = List.filled(256, 0);

      for (final pixel in image) {
        histogram[pixel.r.toInt()]++;
      }

      List<int> cdf = List.filled(256, 0);

      cdf[0] = histogram[0];

      for (int i = 1; i < 256; i++) {
        cdf[i] = cdf[i - 1] + histogram[i];
      }

      final totalPixels = image.width * image.height;

      for (final pixel in image) {
        final gray = pixel.r.toInt();

        final equalized = ((cdf[gray] / totalPixels) * 255).toInt();

        pixel
          ..r = equalized
          ..g = equalized
          ..b = equalized;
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
      appBar: AppBar(title: const Text("Histogram")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            DropdownButton<String>(
              value: operation,

              items: const [
                DropdownMenuItem(
                  value: "Histogram Stretching",
                  child: Text("Histogram Stretching"),
                ),

                DropdownMenuItem(
                  value: "Histogram Equalization",
                  child: Text("Histogram Equalization"),
                ),
              ],

              onChanged: (newValue) {
                setState(() {
                  operation = newValue!;
                });
              },
            ),

            ElevatedButton(
              onPressed: applyHistogram,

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
