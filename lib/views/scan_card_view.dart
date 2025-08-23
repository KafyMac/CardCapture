import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cardcapture/viewmodels/card_scanner_viewmodel.dart';
import 'package:cardcapture/viewmodels/saved_cards_viewmodel.dart';
import 'package:cardcapture/widgets/card_details_form.dart';

class ScanCardView extends StatelessWidget {
  const ScanCardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Visiting Card'),
        actions: [
          Consumer<CardScannerViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.scanState != ScanState.idle) {
                return IconButton(
                  onPressed: () {
                    viewModel.clearResults();
                  },
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<CardScannerViewModel>(
        builder: (context, viewModel, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image selection section
                _buildImageSelectionSection(context, viewModel),

                const SizedBox(height: 24),

                // Image preview section
                if (viewModel.selectedImage != null)
                  _buildImagePreview(viewModel.selectedImage!),

                const SizedBox(height: 24),

                // Status and results section
                _buildStatusSection(context, viewModel),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageSelectionSection(
    BuildContext context,
    CardScannerViewModel viewModel,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.camera_alt, size: 48, color: Colors.blue),
            const SizedBox(height: 16),
            const Text(
              'Select a visiting card to scan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose to capture a new photo or select from gallery',
              style: TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        viewModel.isProcessing
                            ? null
                            : () {
                              viewModel.pickImageFromCamera();
                            },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        viewModel.isProcessing
                            ? null
                            : () {
                              viewModel.pickImageFromGallery();
                            },
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(File imageFile) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Selected Image',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            child: Image.file(
              imageFile,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection(
    BuildContext context,
    CardScannerViewModel viewModel,
  ) {
    switch (viewModel.scanState) {
      case ScanState.idle:
        return const SizedBox.shrink();

      case ScanState.loading:
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Processing image...', style: TextStyle(fontSize: 16)),
                SizedBox(height: 8),
                Text(
                  'Please wait while we extract text from the image',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );

      case ScanState.error:
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Processing Failed',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  viewModel.errorMessage ??
                      'An error occurred while processing the image',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          viewModel.retryProcessing();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          viewModel.clearResults();
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

      case ScanState.success:
        return _buildSuccessSection(context, viewModel);
    }
  }

  Widget _buildSuccessSection(
    BuildContext context,
    CardScannerViewModel viewModel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Text Extracted Successfully!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review and edit the extracted information below',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                if (!viewModel.hasValidData) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning, color: Colors.orange, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Limited information extracted. Please verify and add missing details.',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Card details form
        if (viewModel.extractedCard != null)
          CardDetailsForm(
            card: viewModel.extractedCard!,
            onFieldChanged: viewModel.updateCardField,
            onSave: () async {
              final success = await viewModel.saveVisitingCard();
              if (success && context.mounted) {
                // Refresh saved cards list
                context.read<SavedCardsViewModel>().loadSavedCards();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Visiting card saved successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );

                // Clear the results after successful save
                viewModel.clearResults();
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to save visiting card'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            isLoading: viewModel.isProcessing,
          ),
      ],
    );
  }
}
