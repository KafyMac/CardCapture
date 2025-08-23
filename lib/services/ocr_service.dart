import 'dart:io';

import 'package:cardcapture/models/visiting_card_model.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  // static final TextRecognizer _textRecognizer = TextRecognizer(
  //   script: TextRecognitionScript.latin,
  // );

  static TextRecognizer? _textRecognizer;

  static TextRecognizer get textRecognizer {
    _textRecognizer ??= TextRecognizer();
    return _textRecognizer!;
  }

  /// Extract text from image using Google ML Kit Text Recognition
  static Future<String> extractTextFromImage(String imagePath) async {
    try {
      print('OCR: Starting text extraction from: $imagePath');

      // Check if file exists
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('Image file not found at path: $imagePath');
      }

      print('OCR: File exists, creating InputImage');

      // Create InputImage from file path
      final inputImage = InputImage.fromFilePath(imagePath);

      print('OCR: Processing image with ML Kit');

      // Process image with text recognizer
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );

      print('OCR: Text recognition completed');
      print('OCR: Extracted text length: ${recognizedText.text.length}');
      print('OCR: Extracted text: ${recognizedText.text}');

      if (recognizedText.text.isEmpty) {
        print('OCR: No text found in image');
        throw Exception(
          'No text detected in the image. Please ensure the image is clear and contains readable text.',
        );
      }

      return recognizedText.text;
    } catch (e) {
      print('OCR Error: $e');

      // Provide more specific error messages
      if (e.toString().contains('MlKitException')) {
        throw Exception(
          'ML Kit processing failed. Please try again with a clearer image.',
        );
      } else if (e.toString().contains('FileSystemException')) {
        throw Exception(
          'Could not access the image file. Please try selecting the image again.',
        );
      } else if (e.toString().contains('No text detected')) {
        throw Exception(
          'No text found in the image. Please ensure the business card has clear, readable text.',
        );
      } else {
        throw Exception('Failed to extract text: ${e.toString()}');
      }
    }
  }

  /// Parse extracted text and create VisitingCardModel
  static VisitingCardModel parseVisitingCardText(
    String text,
    String imagePath,
  ) {
    String? name;
    String? phoneNumber;
    String? email;
    String? company;
    String? designation;
    String? address;
    String? website;

    final lines = text.split('\n');
    final allText = text.toLowerCase();

    // Extract email
    final emailRegex = RegExp(
      r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
    );
    final emailMatch = emailRegex.firstMatch(text);
    if (emailMatch != null) {
      email = emailMatch.group(0);
    }

    // Extract phone number (various formats)
    final phoneRegex = RegExp(
      r'(?:\+\d{1,3}[-.\s]?)?\(?\d{1,4}\)?[-.\s]?\d{1,4}[-.\s]?\d{1,9}',
    );
    final phoneMatches = phoneRegex.allMatches(text);
    for (final match in phoneMatches) {
      String phone = match.group(0) ?? '';
      // Filter out numbers that are too short or contain only repeating digits
      if (phone.replaceAll(RegExp(r'[^\d]'), '').length >= 7) {
        phoneNumber = phone.trim();
        break;
      }
    }

    // Extract website/URL
    final urlRegex = RegExp(
      r'(?:www\.|https?://)?[a-zA-Z0-9-]+\.[a-zA-Z]{2,}(?:\.[a-zA-Z]{2,})?',
    );
    final urlMatch = urlRegex.firstMatch(allText);
    if (urlMatch != null) {
      website = urlMatch.group(0);
    }

    // Extract name (usually the first line or line with proper case)
    for (final line in lines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isNotEmpty &&
          !trimmedLine.contains('@') &&
          !phoneRegex.hasMatch(trimmedLine) &&
          trimmedLine.length > 2 &&
          trimmedLine.length < 50) {
        // Check if line has title case (likely a name)
        if (_hasProperNameFormat(trimmedLine)) {
          name = trimmedLine;
          break;
        }
      }
    }

    // Extract company (look for common business keywords or all caps)
    final businessKeywords = [
      'pvt',
      'ltd',
      'llc',
      'corp',
      'inc',
      'company',
      'enterprises',
      'solutions',
      'services',
      'technologies',
      'systems',
    ];

    for (final line in lines) {
      final trimmedLine = line.trim();
      final lowerLine = trimmedLine.toLowerCase();

      if (trimmedLine.isNotEmpty &&
          trimmedLine != name &&
          !trimmedLine.contains('@') &&
          !phoneRegex.hasMatch(trimmedLine)) {
        // Check if contains business keywords
        if (businessKeywords.any((keyword) => lowerLine.contains(keyword))) {
          company = trimmedLine;
          break;
        }

        // Check if line is mostly uppercase (common for company names)
        if (trimmedLine.toUpperCase() == trimmedLine &&
            trimmedLine.length > 3) {
          company = trimmedLine;
          break;
        }
      }
    }

    // Extract designation (look for common titles)
    final designationKeywords = [
      'ceo',
      'cto',
      'manager',
      'director',
      'executive',
      'officer',
      'president',
      'vice',
      'head',
      'lead',
      'senior',
      'junior',
      'developer',
      'engineer',
      'analyst',
      'consultant',
      'advisor',
    ];

    for (final line in lines) {
      final trimmedLine = line.trim();
      final lowerLine = trimmedLine.toLowerCase();

      if (trimmedLine.isNotEmpty &&
          trimmedLine != name &&
          trimmedLine != company &&
          !trimmedLine.contains('@') &&
          !phoneRegex.hasMatch(trimmedLine)) {
        if (designationKeywords.any((keyword) => lowerLine.contains(keyword))) {
          designation = trimmedLine;
          break;
        }
      }
    }

    // Extract address (usually longer lines with address indicators)
    final addressKeywords = [
      'street',
      'road',
      'avenue',
      'drive',
      'lane',
      'city',
      'state',
      'zip',
      'postal',
      'building',
      'floor',
      'suite',
      'apt',
      'address',
    ];

    for (final line in lines) {
      final trimmedLine = line.trim();
      final lowerLine = trimmedLine.toLowerCase();

      if (trimmedLine.isNotEmpty &&
          trimmedLine != name &&
          trimmedLine != company &&
          trimmedLine != designation &&
          !trimmedLine.contains('@') &&
          !phoneRegex.hasMatch(trimmedLine) &&
          trimmedLine.length > 10) {
        if (addressKeywords.any((keyword) => lowerLine.contains(keyword))) {
          address = trimmedLine;
          break;
        }
      }
    }

    return VisitingCardModel(
      name: name,
      phoneNumber: phoneNumber,
      email: email,
      company: company,
      designation: designation,
      address: address,
      website: website,
      rawText: text,
      imagePath: imagePath,
      createdAt: DateTime.now(),
    );
  }

  /// Check if text has proper name formatting
  static bool _hasProperNameFormat(String text) {
    // Check for title case (first letter of each word is uppercase)
    final words = text.split(' ');
    if (words.length > 4)
      return false; // Names usually don't have more than 4 words

    for (final word in words) {
      if (word.isNotEmpty && word[0] != word[0].toUpperCase()) {
        return false;
      }
    }
    return true;
  }

  /// Dispose resources
  static void dispose() {
    _textRecognizer?.close();
  }
}
