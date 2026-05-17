// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class ColorOperationScreen extends StatefulWidget {
  const ColorOperationScreen({super.key});

  @override
  State<ColorOperationScreen> createState() => _ColorOperationScreenState();
}

class _ColorOperationScreenState extends State<ColorOperationScreen> {
  String operation = "Change Red";

  double value = 50;

  Uint8List? resultImage;

  Future<void> applyColorOperation() async {
    final bytes = await rootBundle.load("assets/images/Dod.jpg");

    final imageBytes = bytes.buffer.asUint8List();

    final image = img.decodeImage(imageBytes);

    if (image == null) return;

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);

        double r = pixel.r.toDouble();
        double g = pixel.g.toDouble();
        double b = pixel.b.toDouble();

        switch (operation) {
          case "Change Red":
            r += value;

            break;

          case "Swap R to G":
            final temp = r;

            r = g;

            g = temp;

            break;

          case "Eliminate Red":
            r = 0;

            break;
        }

        image.setPixelRgb(
          x,
          y,

          r.clamp(0, 255).toInt(),
          g.clamp(0, 255).toInt(),
          b.clamp(0, 255).toInt(),
        );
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
      appBar: AppBar(title: const Text("Color Image Operations")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            DropdownButton<String>(
              value: operation,

              items: const [
                DropdownMenuItem(
                  value: "Change Red",
                  child: Text("Change Red"),
                ),

                DropdownMenuItem(
                  value: "Swap R to G",
                  child: Text("Swap R to G"),
                ),

                DropdownMenuItem(
                  value: "Eliminate Red",
                  child: Text("Eliminate Red"),
                ),
              ],

              onChanged: (newValue) {
                setState(() {
                  operation = newValue!;
                });
              },
            ),

            const SizedBox(height: 20),

            if (operation == "Change Red")
              Column(
                children: [
                  Text("Value : ${value.toInt()}"),

                  Slider(
                    min: 0,
                    max: 255,

                    value: value,

                    onChanged: (newValue) {
                      setState(() {
                        value = newValue;
                      });
                    },
                  ),
                ],
              ),

            ElevatedButton(
              onPressed: applyColorOperation,

              child: const Text("Apply"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text("Original"),

                        const SizedBox(height: 10),

                        Expanded(
                          child: Image.asset(
                            "assets/images/Dod.jpg",

                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      children: [
                        const Text("Result"),

                        const SizedBox(height: 10),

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
          ],
        ),
      ),
    );
  }
}
