// ignore_for_file: strict_top_level_inference

import 'package:image_processing/core/responsive/dimentions.dart';

extension Extensions on num {
  get h => Dimensions.deviceHeightPercentage() * this;
  get w => Dimensions.deviceWidthPercentage() * this;
  get r => Dimensions.deviceShortestSidePercentage() * this;
  get s => Dimensions.deviceShortestSidePercentage() * this;
}
