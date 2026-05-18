import 'package:flutter/material.dart';
import 'package:image_processing/core/responsive/extentions.dart';
import 'package:image_processing/features/process/view/neighborhood.dart';
import 'package:image_processing/features/process/view/Color_image_operation.dart';
import 'package:image_processing/features/process/view/edge_detection_screen.dart';
import 'package:image_processing/features/process/view/histogram.dart';
import 'package:image_processing/features/process/view/morph.dart';
import 'package:image_processing/features/process/view/noise_screen.dart';
import 'package:image_processing/features/process/view/point_process.dart';
import 'package:image_processing/features/process/view/segmentation.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  static List<String> processes = [
    "Point operation",
    "Color image operation",
    "Image histogram",
    "Neighborhood processing",
    "Image Restoration",
    "Image segmentation",
    "Edge Detection",
    "Mathematical Morphology",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Choose a process to apply on your image!",
          style: TextStyle(fontSize: 24.r, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Image.asset(
              'assets/images/img.jpg',
              fit: BoxFit.cover,
              cacheHeight: 2000,
              cacheWidth: 2000,
            ),
          ),

          SingleChildScrollView(
            child: Column(
              children: [
                Column(
                  children: [
                    SizedBox(height: 50.h),
                    Row(
                      children: [
                        CustomCard(
                          name: processes[0],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PointOperationScreen(),
                              ),
                            );
                          },
                        ),
                        CustomCard(
                          name: processes[1],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ColorOperationScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        CustomCard(
                          name: processes[2],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HistogramScreen(),
                              ),
                            );
                          },
                        ),
                        CustomCard(
                          name: processes[3],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NeighborhoodScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        CustomCard(
                          name: processes[4],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => NoiseScreen()),
                            );
                          },
                        ),
                        CustomCard(
                          name: processes[5],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SegmentationScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        CustomCard(
                          name: processes[6],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EdgeDetectionScreen(),
                              ),
                            );
                          },
                        ),
                        CustomCard(
                          name: processes[7],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MorphologyScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CustomCard extends StatelessWidget {
  const CustomCard({super.key, required this.name, this.onTap});
  final String name;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 220.h,
        width: 230.w,
        margin: EdgeInsets.all(10.r),
        padding: EdgeInsets.all(20.r),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          name,
          style: TextStyle(
            fontSize: 20.r,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
