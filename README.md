# CardCapture App

A Flutter mobile application that extracts and saves details from scanned visiting cards using OCR technology.

## Features

- **Image Capture & Selection**: Capture images using camera or select from gallery
- **OCR Text Extraction**: Extract text from visiting cards using Google ML Kit
- **Smart Parsing**: Automatically identify and parse contact information (name, phone, email, company, etc.)
- **Data Management**: Save, edit, search, and delete visiting card information
- **Local Storage**: Store data locally using SQLite database
- **Image Processing**: Enhance images for better OCR accuracy
- **MVVM Architecture**: Clean architecture with Provider state management

## Architecture

The app follows **MVVM (Model-View-ViewModel)** architecture pattern with **Provider** for state management:

```
lib/
├── main.dart                          # App entry point
├── models/                            # Data models
│   └── visiting_card_model.dart
├── viewmodels/                        # Business logic & state
│   ├── card_scanner_viewmodel.dart
│   └── saved_cards_viewmodel.dart
├── views/                             # UI screens
│   ├── home_view.dart
│   ├── scan_card_view.dart
│   ├── saved_cards_view.dart
│   └── card_detail_view.dart
├── widgets/                           # Reusable UI components
│   ├── card_details_form.dart
│   └── card_list_item.dart
├── services/                          # Business services
│   ├── database_service.dart
│   ├── ocr_service.dart
│   └── image_service.dart
└── utils/
    └── permissions_helper.dart
```

## Dependencies

### Core Dependencies
- `flutter: sdk`
- `provider: ^6.1.1` - State management
- `image_picker: ^1.0.4` - Image selection/capture
- `google_mlkit_text_recognition: ^0.10.0` - OCR functionality
- `image: ^4.1.3` - Image processing
- `sqflite: ^2.3.0` - Local database
- `shared_preferences: ^2.2.2` - Simple data storage
- `path: ^1.8.3` - File path utilities
- `permission_handler: ^11.0.1` - Permission management

## Installation & Setup

### 1. Clone the Repository
```bash
git clone <repository-url>
cd visiting_card_scanner
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Android Setup
- Minimum SDK version: 21
- Target SDK version: 34
- Required permissions are already configured in `android/app/src/main/AndroidManifest.xml`

### 4. Build & Run
```bash
# Debug build
flutter run

# Release APK
flutter build apk --release

# Release Bundle
flutter build appbundle --release
```

## Usage

### 1. Scanning Cards
- Open the app and navigate to "Scan Card" tab
- Choose to capture a new photo or select from gallery
- The app automatically processes the image and extracts text
- Review and edit the extracted information
- Save the card to local storage

### 2. Managing Saved Cards
- Navigate to "Saved Cards" tab to view all saved cards
- Use search functionality to find specific cards
- Tap on a card to view details, edit, or delete
- Export cards data as text

### 3. Editing Cards
- Tap on any saved card to view details
- Use the edit button to modify information
- Changes are automatically validated and saved

## OCR Technology

The app uses **Google ML Kit Text Recognition** for OCR functionality:

### Text Extraction Process
1. **Image Enhancement**: Converts to grayscale, adjusts contrast, applies sharpening
2. **Text Detection**: Uses ML Kit to detect and extract all text from the image
3. **Smart Parsing**: Applies regex patterns and keyword matching to identify:
   - Names (title case detection)
   - Phone numbers (multiple format support)
   - Email addresses (standard email regex)
   - Company names (business keywords, uppercase detection)
   - Designations (title keywords)
   - Addresses (address indicators)
   - Websites (URL patterns)

### Supported Text Formats
- **Phone Numbers**: +1-234-567-8900, (123) 456-7890, 123.456.7890, etc.
- **Email Addresses**: Standard email format validation
- **URLs**: www.example.com, https://example.com, example.com
- **Multiple Languages**: Supports Latin script languages

## Database Schema

```sql
CREATE TABLE visiting_cards (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    phone_number TEXT,
    email TEXT,
    company TEXT,
    designation TEXT,
    address TEXT,
    website TEXT,
    raw_text TEXT NOT NULL,
    image_path TEXT NOT NULL,
    created_at TEXT NOT NULL
);
```

## Error Handling

The app implements comprehensive error handling:

- **Image Processing Errors**: Graceful handling of corrupted/invalid images
- **OCR Failures**: Retry mechanisms and user-friendly error messages
- **Database Errors**: Transaction rollback and data integrity checks
- **Permission Denials**: Guided permission request flow
- **Network Issues**: Offline-first approach with local storage

## Performance Optimizations

- **Image Compression**: Automatic image resizing and compression
- **Lazy Loading**: Efficient list rendering for large datasets
- **Memory Management**: Proper disposal of resources and controllers
- **Database Indexing**: Optimized queries for search functionality

## Known Limitations

1. **OCR Accuracy**: Depends on image quality and text clarity
2. **Language Support**: Currently optimized for Latin script languages
3. **Complex Layouts**: May struggle with heavily stylized or complex card designs
4. **Handwritten Text**: Limited support for handwritten information
5. **Small Text**: Very small fonts may not be detected accurately

## Future Enhancements

- [ ] Cloud backup and sync
- [ ] Export to contacts app
- [ ] QR code generation for cards
- [ ] Multi-language OCR support
- [ ] Business card template recognition
- [ ] Integration with CRM systems
- [ ] Batch processing of multiple cards
- [ ] AI-powered data validation

## Testing

### Manual Testing Scenarios
1. **Happy Path**: Scan clear business card → Verify extracted data → Save successfully
2. **Poor Image Quality**: Test with blurry/dark images → Verify error handling
3. **Missing Information**: Test cards with limited info → Verify partial extraction
4. **Permission Handling**: Test without permissions → Verify permission flow
5. **Database Operations**: Test CRUD operations → Verify data persistence
6. **Search Functionality**: Test various search terms → Verify result accuracy

### Device Testing
- Test on various Android devices (different screen sizes, OS versions)
- Test camera functionality on different devices
- Test performance with large datasets
- Test memory usage during image processing

## Troubleshooting

### Common Issues

**1. OCR Not Working**
- Ensure image quality is good (well-lit, clear text)
- Try different image formats
- Check if Google ML Kit is properly initialized

**2. Camera Permission Denied**
- Go to app settings and manually grant camera permission
- Restart the app after granting permissions

**3. Images Not Saving**
- Check storage permissions
- Verify available storage space
- Check file path accessibility

**4. Database Errors**
- Clear app data and restart
- Check for corrupted database files
- Verify SQLite compatibility

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make changes following the existing code style
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Technical Specifications

- **Flutter Version**: 3.0+
- **Dart Version**: 3.0+
- **Minimum Android Version**: Android 5.0 (API level 21)
- **Target Android Version**: Android 14 (API level 34)
- **Architecture**: MVVM with Provider
- **Database**: SQLite
- **OCR Engine**: Google ML Kit Text Recognition
- **Image Processing**: Dart image library

## Support

For issues, feature requests, or contributions, please create an issue in the repository or contact the development team.