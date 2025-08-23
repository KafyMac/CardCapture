import 'dart:io';
import 'package:cardcapture/models/visiting_card_model.dart';
import 'package:cardcapture/services/database_service.dart';
import 'package:cardcapture/services/image_service.dart';
import 'package:cardcapture/services/ocr_service.dart';
import 'package:flutter/material.dart';

enum ScanState { idle, loading, success, error }

class CardScannerViewModel extends ChangeNotifier {
  File? _selectedImage;
  VisitingCardModel? _extractedCard;
  ScanState _scanState = ScanState.idle;
  String? _errorMessage;
  bool _isProcessing = false;

  // Getters
  File? get selectedImage => _selectedImage;
  VisitingCardModel? get extractedCard => _extractedCard;
  ScanState get scanState => _scanState;
  String? get errorMessage => _errorMessage;
  bool get isProcessing => _isProcessing;

  /// Pick image from camera
  Future<void> pickImageFromCamera() async {
    try {
      _setScanState(ScanState.loading);
      _isProcessing = true;

      final image = await ImageService.pickImageFromCamera();
      if (image != null) {
        _selectedImage = image;
        await _processSelectedImage();
      } else {
        _setScanState(ScanState.idle);
      }
    } catch (e) {
      _handleError('Failed to capture image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  /// Pick image from gallery
  Future<void> pickImageFromGallery() async {
    try {
      _setScanState(ScanState.loading);
      _isProcessing = true;

      final image = await ImageService.pickImageFromGallery();
      if (image != null) {
        _selectedImage = image;
        await _processSelectedImage();
      } else {
        _setScanState(ScanState.idle);
      }
    } catch (e) {
      _handleError('Failed to select image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  // Temporarily modify your card_scanner_viewmodel.dart processSelectedImage method:

  Future<void> _processSelectedImage() async {
    if (_selectedImage == null) return;

    try {
      print('ViewModel: Starting image processing');

      // Save the original image to app directory
      print('ViewModel: Saving original image');
      final savedImagePath = await ImageService.saveImageToAppDirectory(
        _selectedImage!,
      );
      print('ViewModel: Image saved to: $savedImagePath');

      // TRY OCR ON ORIGINAL IMAGE FIRST (skip processing)
      print('ViewModel: Testing OCR on original image');
      try {
        final originalText = await OcrService.extractTextFromImage(
          _selectedImage!.path,
        );
        print(
          'ViewModel: Original image OCR result length: ${originalText.length}',
        );

        if (originalText.trim().isNotEmpty) {
          print('ViewModel: SUCCESS with original image!');
          _extractedCard = OcrService.parseVisitingCardText(
            originalText,
            savedImagePath,
          );
          _setScanState(ScanState.success);
          return;
        }
      } catch (e) {
        print('ViewModel: Original image OCR failed: $e');
      }

      // If original failed, try processed image
      print('ViewModel: Processing image for OCR');
      final processedImage = await ImageService.processImageForOCR(
        _selectedImage!,
      );
      print('ViewModel: Image processed: ${processedImage.path}');

      // Extract text using OCR
      print('ViewModel: Starting OCR extraction on processed image');
      final extractedText = await OcrService.extractTextFromImage(
        processedImage.path,
      );
      print('ViewModel: OCR completed, text length: ${extractedText.length}');

      if (extractedText.trim().isEmpty) {
        _handleError(
          'No text found in the image. Please try with a clearer image or ensure the business card contains readable text.\n\nTips:\n• Use good lighting\n• Hold camera steady\n• Ensure text is clearly visible\n• Try with a printed business card',
        );
        return;
      }

      // Parse the extracted text
      print('ViewModel: Parsing extracted text');
      _extractedCard = OcrService.parseVisitingCardText(
        extractedText,
        savedImagePath,
      );
      print('ViewModel: Text parsing completed');

      _setScanState(ScanState.success);
    } catch (e) {
      print('ViewModel: Error during image processing: $e');

      String errorMessage = 'Failed to process image. ';

      if (e.toString().contains('No text detected') ||
          e.toString().contains('No text found')) {
        errorMessage =
            'No readable text found in the image.\n\nPlease ensure:\n'
            '• The image is clear and well-lit\n'
            '• The text is not too small\n'
            '• The business card is fully visible\n'
            '• Try with a different business card';
      } else {
        errorMessage += e.toString().replaceAll('Exception: ', '');
      }

      _handleError(errorMessage);
    }
  }

  /// Save the extracted visiting card to database
  Future<bool> saveVisitingCard() async {
    if (_extractedCard == null) return false;

    try {
      _isProcessing = true;
      notifyListeners();

      await DatabaseService.instance.insertVisitingCard(_extractedCard!);
      return true;
    } catch (e) {
      _handleError('Failed to save visiting card: $e');
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Update visiting card details
  void updateCardField(String field, String value) {
    if (_extractedCard == null) return;

    switch (field) {
      case 'name':
        _extractedCard = _extractedCard!.copyWith(
          name: value.isEmpty ? null : value,
        );
        break;
      case 'phoneNumber':
        _extractedCard = _extractedCard!.copyWith(
          phoneNumber: value.isEmpty ? null : value,
        );
        break;
      case 'email':
        _extractedCard = _extractedCard!.copyWith(
          email: value.isEmpty ? null : value,
        );
        break;
      case 'company':
        _extractedCard = _extractedCard!.copyWith(
          company: value.isEmpty ? null : value,
        );
        break;
      case 'designation':
        _extractedCard = _extractedCard!.copyWith(
          designation: value.isEmpty ? null : value,
        );
        break;
      case 'address':
        _extractedCard = _extractedCard!.copyWith(
          address: value.isEmpty ? null : value,
        );
        break;
      case 'website':
        _extractedCard = _extractedCard!.copyWith(
          website: value.isEmpty ? null : value,
        );
        break;
    }
    notifyListeners();
  }

  /// Clear current scan results
  void clearResults() {
    _selectedImage = null;
    _extractedCard = null;
    _setScanState(ScanState.idle);
    _errorMessage = null;
  }

  /// Retry processing the current image
  Future<void> retryProcessing() async {
    if (_selectedImage != null) {
      _setScanState(ScanState.loading);
      await _processSelectedImage();
    }
  }

  /// Set scan state and notify listeners
  void _setScanState(ScanState state) {
    _scanState = state;
    notifyListeners();
  }

  /// Handle errors
  void _handleError(String message) {
    _errorMessage = message;
    _setScanState(ScanState.error);
    debugPrint('CardScannerViewModel Error: $message');
  }

  /// Check if extracted data has required fields
  bool get hasValidData {
    if (_extractedCard == null) return false;
    return _extractedCard!.name != null ||
        _extractedCard!.phoneNumber != null ||
        _extractedCard!.email != null;
  }

  @override
  void dispose() {
    // Clean up resources
    super.dispose();
  }
}
