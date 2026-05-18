import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class PointOperationScreen extends StatefulWidget {
  const PointOperationScreen({super.key});

  @override
  State<PointOperationScreen> createState() => _PointOperationScreenState();
}

class _PointOperationScreenState extends State<PointOperationScreen> {
  String operation = "Addition";

  double value = 50;

  Uint8List? resultImage;

  Future<void> applyOperation() async {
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
          case "Addition":
            r += value;
            g += value;
            b += value;
            break;

          case "Subtraction":
            r -= value;
            g -= value;
            b -= value;

            break;

          case "Division":
            final divisor = value == 0 ? 1 : value;

            r /= divisor;
            g /= divisor;
            b /= divisor;

            break;

          case "Complement":
            r = 255 - r;
            g = 255 - g;
            b = 255 - b;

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
      appBar: AppBar(title: const Text("Point Operations")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            DropdownButton<String>(
              value: operation,

              items: const [
                DropdownMenuItem(value: "Addition", child: Text("Addition")),

                DropdownMenuItem(
                  value: "Subtraction",
                  child: Text("Subtraction"),
                ),

                DropdownMenuItem(value: "Division", child: Text("Division")),

                DropdownMenuItem(
                  value: "Complement",
                  child: Text("Complement"),
                ),
              ],

              onChanged: (newValue) {
                setState(() {
                  operation = newValue!;
                });
              },
            ),

            const SizedBox(height: 20),

            if (operation != "Complement")
              Column(
                children: [
                  Text("Value : ${value.toInt()}"),

                  Slider(
                    min: 1,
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
              onPressed: applyOperation,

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
