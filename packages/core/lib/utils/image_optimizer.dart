import 'dart:math';

/// Image dimension bounds and compression targets for fast food-marketplace loading.
class ImageOptimizationConfig {
  final int maxWidth;
  final int maxHeight;
  final int maxBytes;
  final int targetQuality;

  const ImageOptimizationConfig({
    this.maxWidth = 1200,
    this.maxHeight = 1200,
    this.maxBytes = 512 * 1024, // 500 KB
    this.targetQuality = 80,
  });

  static const ImageOptimizationConfig dishImage = ImageOptimizationConfig(
    maxWidth: 1200,
    maxHeight: 1200,
    maxBytes: 512 * 1024,
    targetQuality: 80,
  );

  static const ImageOptimizationConfig avatar = ImageOptimizationConfig(
    maxWidth: 400,
    maxHeight: 400,
    maxBytes: 150 * 1024, // 150 KB
    targetQuality: 85,
  );

  static const ImageOptimizationConfig banner = ImageOptimizationConfig(
    maxWidth: 1600,
    maxHeight: 800,
    maxBytes: 600 * 1024,
    targetQuality: 80,
  );
}

class ImageDimensions {
  final int width;
  final int height;

  const ImageDimensions(this.width, this.height);
}

class ImageOptimizer {
  /// Calculates downscaled dimensions while strictly maintaining the aspect ratio
  static ImageDimensions calculateTargetDimensions(
    int width,
    int height, {
    int maxWidth = 1200,
    int maxHeight = 1200,
  }) {
    if (width <= maxWidth && height <= maxHeight) {
      return ImageDimensions(width, height);
    }

    final double widthRatio = maxWidth / width;
    final double heightRatio = maxHeight / height;
    final double ratio = min(widthRatio, heightRatio);

    return ImageDimensions(
      (width * ratio).round(),
      (height * ratio).round(),
    );
  }

  /// Validates whether an image payload meets upload performance constraints
  static bool isValidFileSize(int byteSize, {int maxBytes = 512 * 1024}) {
    return byteSize <= maxBytes;
  }

  /// Recommends compression quality (0-100) based on source byte size
  static int recommendedQuality(int sourceByteSize) {
    if (sourceByteSize > 2 * 1024 * 1024) return 65; // >2MB -> aggressive compression
    if (sourceByteSize > 1024 * 1024) return 75;     // >1MB -> medium compression
    return 85;                                       // <1MB -> high quality
  }
}
