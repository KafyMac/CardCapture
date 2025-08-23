import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

import 'package:path/path.dart' as path;

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  static Future<File> processImageForOCR(File imageFile) async {
    try {
      print('ImageService: Starting image processing');
      print(
        'ImageService: Original file size: ${await imageFile.length()} bytes',
      );

      // Read image
      final imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);

      if (image == null) {
        throw Exception('Failed to decode image');
      }

      print(
        'ImageService: Original dimensions: ${image.width}x${image.height}',
      );

      // Apply image enhancements for better OCR
      image = _enhanceImageForOCR(image);

      print(
        'ImageService: Enhanced dimensions: ${image.width}x${image.height}',
      );

      // Save processed image
      final processedImagePath = await _saveProcessedImage(image);
      final processedFile = File(processedImagePath);

      print(
        'ImageService: Processed file size: ${await processedFile.length()} bytes',
      );
      print('ImageService: Processed file path: $processedImagePath');

      return processedFile;
    } catch (e) {
      print('ImageService: Error processing image: $e');
      throw Exception('Failed to process image: $e');
    }
  }

  // Also update the enhancement method to be less aggressive:
  static img.Image _enhanceImageForOCR(img.Image image) {
    print('ImageService: Starting image enhancement');

    // Resize if image is too large (but not too small)
    if (image.width > 2000 || image.height > 2000) {
      print('ImageService: Resizing large image');
      image = img.copyResize(image, width: 1500);
    }

    // Don't convert to grayscale immediately - try with color first
    // image = img.grayscale(image);

    // Increase contrast more gently
    image = img.contrast(image, contrast: 1.1);

    // Skip sharpening for now as it might be too aggressive
    // image = img.convolution(image, filter: [
    //   0, -1, 0,
    //   -1, 5, -1,
    //   0, -1, 0
    // ]);

    print('ImageService: Image enhancement completed');
    return image;
  }

  /// Pick image from camera
  static Future<File?> pickImageFromCamera() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image from camera: $e');
    }
  }

  /// Pick image from gallery
  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image from gallery: $e');
    }
  }

  // /// Process and enhance image for better OCR results
  // static Future<File> processImageForOCR(File imageFile) async {
  //   try {
  //     // Read image
  //     final imageBytes = await imageFile.readAsBytes();
  //     img.Image? image = img.decodeImage(imageBytes);

  //     if (image == null) {
  //       throw Exception('Failed to decode image');
  //     }

  //     // Apply image enhancements for better OCR
  //     image = _enhanceImageForOCR(image);

  //     // Save processed image
  //     final processedImagePath = await _saveProcessedImage(image);
  //     return File(processedImagePath);
  //   } catch (e) {
  //     throw Exception('Failed to process image: $e');
  //   }
  // }

  // /// Apply image enhancements for better OCR results
  // static img.Image _enhanceImageForOCR(img.Image image) {
  //   // Resize if image is too large
  //   if (image.width > 1920 || image.height > 1080) {
  //     image = img.copyResize(image, width: 1920);
  //   }

  //   // Convert to grayscale for better text recognition
  //   image = img.grayscale(image);

  //   // Increase contrast
  //   image = img.contrast(image, contrast: 1.2);

  //   // Apply slight sharpening
  //   image = img.convolution(image, filter: [0, -1, 0, -1, 5, -1, 0, -1, 0]);

  //   return image;
  // }

  /// Save processed image to app directory
  static Future<String> _saveProcessedImage(img.Image image) async {
    final appDir = Directory.systemTemp;
    final imagesDir = Directory(path.join(appDir.path, 'visiting_cards'));

    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'visiting_card_$timestamp.png';
    final filePath = path.join(imagesDir.path, fileName);

    final file = File(filePath);
    await file.writeAsBytes(img.encodePng(image));

    return filePath;
  }

  /// Save original image to app directory
  static Future<String> saveImageToAppDirectory(File originalFile) async {
    final appDir = Directory.systemTemp;
    final imagesDir = Directory(path.join(appDir.path, 'visiting_cards'));

    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'original_$timestamp.png';
    final filePath = path.join(imagesDir.path, fileName);

    await originalFile.copy(filePath);
    return filePath;
  }

  /// Detect visiting card in image (simplified rectangle detection)
  static img.Image detectVisitingCard(img.Image image) {
    // For now, return the original image
    // In a real implementation, you would use computer vision algorithms
    // to detect rectangular shapes and crop the visiting card area
    return image;
  }

  /// Get image file from path
  static File? getImageFile(String imagePath) {
    try {
      final file = File(imagePath);
      if (file.existsSync()) {
        return file;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Delete image file
  static Future<bool> deleteImageFile(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
