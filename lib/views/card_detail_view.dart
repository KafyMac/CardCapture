import 'dart:io';
import 'package:cardcapture/models/visiting_card_model.dart';
import 'package:cardcapture/viewmodels/saved_cards_viewmodel.dart';
import 'package:cardcapture/widgets/card_details_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class CardDetailView extends StatefulWidget {
  final VisitingCardModel card;

  const CardDetailView({super.key, required this.card});

  @override
  State<CardDetailView> createState() => _CardDetailViewState();
}

class _CardDetailViewState extends State<CardDetailView> {
  late VisitingCardModel _editableCard;
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _editableCard = widget.card;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editableCard.name ?? 'Card Details'),
        actions: [
          if (!_isEditing)
            IconButton(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              icon: const Icon(Icons.edit),
              tooltip: 'Edit',
            ),
          if (_isEditing) ...[
            IconButton(
              onPressed:
                  _isLoading
                      ? null
                      : () {
                        setState(() {
                          _isEditing = false;
                          _editableCard = widget.card; // Reset changes
                        });
                      },
              icon: const Icon(Icons.close),
              tooltip: 'Cancel',
            ),
            IconButton(
              onPressed: _isLoading ? null : _saveChanges,
              icon: const Icon(Icons.save),
              tooltip: 'Save',
            ),
          ],
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _showDeleteDialog();
                  break;
                case 'raw_text':
                  _showRawTextDialog();
                  break;
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'raw_text',
                    child: Row(
                      children: [
                        Icon(Icons.text_fields),
                        SizedBox(width: 8),
                        Text('View Raw Text'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image preview
                    _buildImagePreview(),

                    const SizedBox(height: 24),

                    // Card details
                    if (_isEditing)
                      CardDetailsForm(
                        card: _editableCard,
                        onFieldChanged: _updateField,
                        onSave: _saveChanges,
                        isLoading: _isLoading,
                        showSaveButton: false, // We handle save in the app bar
                      )
                    else
                      _buildReadOnlyDetails(),

                    const SizedBox(height: 24),

                    // Metadata
                    _buildMetadata(),
                  ],
                ),
              ),
    );
  }

  Widget _buildImagePreview() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Original Image',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            child:
                File(_editableCard.imagePath).existsSync()
                    ? Image.file(
                      File(_editableCard.imagePath),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    )
                    : Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey[200],
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Image not found',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (_editableCard.name != null)
              _buildInfoRow(Icons.person, 'Name', _editableCard.name!),

            if (_editableCard.designation != null)
              _buildInfoRow(
                Icons.work,
                'Designation',
                _editableCard.designation!,
              ),

            if (_editableCard.company != null)
              _buildInfoRow(Icons.business, 'Company', _editableCard.company!),

            if (_editableCard.phoneNumber != null)
              _buildInfoRow(
                Icons.phone,
                'Phone',
                _editableCard.phoneNumber!,
                copyable: true,
                actionIcon: Icons.call,
              ),

            if (_editableCard.email != null)
              _buildInfoRow(
                Icons.email,
                'Email',
                _editableCard.email!,
                copyable: true,
                actionIcon: Icons.mail,
              ),

            if (_editableCard.website != null)
              _buildInfoRow(
                Icons.language,
                'Website',
                _editableCard.website!,
                copyable: true,
              ),

            if (_editableCard.address != null)
              _buildInfoRow(
                Icons.location_on,
                'Address',
                _editableCard.address!,
                copyable: true,
                actionIcon: Icons.map,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool copyable = false,
    IconData? actionIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          if (copyable)
            IconButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$label copied to clipboard'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.copy, size: 18),
              tooltip: 'Copy',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          if (actionIcon != null && !copyable)
            IconButton(
              onPressed: () {
                // Handle action (call, email, map, etc.)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${label.toLowerCase()} action would be implemented here',
                    ),
                  ),
                );
              },
              icon: Icon(actionIcon, size: 18),
              tooltip: 'Action',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
        ],
      ),
    );
  }

  Widget _buildMetadata() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Metadata',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            _buildMetadataRow('Card ID', '${_editableCard.id}'),
            _buildMetadataRow(
              'Created',
              _formatDateTime(_editableCard.createdAt),
            ),
            _buildMetadataRow(
              'Raw Text Length',
              '${_editableCard.rawText.length} characters',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _updateField(String field, String value) {
    setState(() {
      switch (field) {
        case 'name':
          _editableCard = _editableCard.copyWith(
            name: value.isEmpty ? null : value,
          );
          break;
        case 'phoneNumber':
          _editableCard = _editableCard.copyWith(
            phoneNumber: value.isEmpty ? null : value,
          );
          break;
        case 'email':
          _editableCard = _editableCard.copyWith(
            email: value.isEmpty ? null : value,
          );
          break;
        case 'company':
          _editableCard = _editableCard.copyWith(
            company: value.isEmpty ? null : value,
          );
          break;
        case 'designation':
          _editableCard = _editableCard.copyWith(
            designation: value.isEmpty ? null : value,
          );
          break;
        case 'address':
          _editableCard = _editableCard.copyWith(
            address: value.isEmpty ? null : value,
          );
          break;
        case 'website':
          _editableCard = _editableCard.copyWith(
            website: value.isEmpty ? null : value,
          );
          break;
      }
    });
  }

  Future<void> _saveChanges() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final viewModel = context.read<SavedCardsViewModel>();
      final success = await viewModel.updateCard(_editableCard);

      if (success && mounted) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Card updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update card'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Card'),
            content: const Text(
              'Are you sure you want to delete this visiting card? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop(); // Close dialog first

                  final viewModel = context.read<SavedCardsViewModel>();
                  final success = await viewModel.deleteCard(_editableCard.id!);

                  if (success && mounted) {
                    Navigator.of(context).pop(); // Go back to list
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Card deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  void _showRawTextDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Raw Extracted Text'),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: SingleChildScrollView(
                child: SelectableText(
                  _editableCard.rawText.isNotEmpty
                      ? _editableCard.rawText
                      : 'No raw text available',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
              ElevatedButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _editableCard.rawText));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Raw text copied to clipboard'),
                    ),
                  );
                },
                child: const Text('Copy'),
              ),
            ],
          ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
