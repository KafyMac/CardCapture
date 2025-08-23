import 'package:cardcapture/models/visiting_card_model.dart';
import 'package:flutter/material.dart';

class CardDetailsForm extends StatefulWidget {
  final VisitingCardModel card;
  final Function(String field, String value) onFieldChanged;
  final VoidCallback onSave;
  final bool isLoading;
  final bool showSaveButton;

  const CardDetailsForm({
    super.key,
    required this.card,
    required this.onFieldChanged,
    required this.onSave,
    this.isLoading = false,
    this.showSaveButton = true,
  });

  @override
  State<CardDetailsForm> createState() => _CardDetailsFormState();
}

class _CardDetailsFormState extends State<CardDetailsForm> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _controllers['name'] = TextEditingController(text: widget.card.name ?? '');
    _controllers['phoneNumber'] = TextEditingController(
      text: widget.card.phoneNumber ?? '',
    );
    _controllers['email'] = TextEditingController(
      text: widget.card.email ?? '',
    );
    _controllers['company'] = TextEditingController(
      text: widget.card.company ?? '',
    );
    _controllers['designation'] = TextEditingController(
      text: widget.card.designation ?? '',
    );
    _controllers['address'] = TextEditingController(
      text: widget.card.address ?? '',
    );
    _controllers['website'] = TextEditingController(
      text: widget.card.website ?? '',
    );

    // Add listeners
    _controllers.forEach((field, controller) {
      controller.addListener(() {
        widget.onFieldChanged(field, controller.text);
      });
    });
  }

  @override
  void dispose() {
    _controllers.forEach((_, controller) {
      controller.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Contact Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Name field
            _buildTextField(
              controller: _controllers['name']!,
              label: 'Name',
              icon: Icons.person,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
            ),

            const SizedBox(height: 16),

            // Company and Designation in a row
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _controllers['company']!,
                    label: 'Company',
                    icon: Icons.business,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _controllers['designation']!,
                    label: 'Designation',
                    icon: Icons.work,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Phone field
            _buildTextField(
              controller: _controllers['phoneNumber']!,
              label: 'Phone Number',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),

            const SizedBox(height: 16),

            // Email field
            _buildTextField(
              controller: _controllers['email']!,
              label: 'Email Address',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),

            const SizedBox(height: 16),

            // Website field
            _buildTextField(
              controller: _controllers['website']!,
              label: 'Website',
              icon: Icons.language,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
            ),

            const SizedBox(height: 16),

            // Address field
            _buildTextField(
              controller: _controllers['address']!,
              label: 'Address',
              icon: Icons.location_on,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
            ),

            if (widget.showSaveButton) ...[
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: widget.isLoading ? null : widget.onSave,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child:
                    widget.isLoading
                        ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Saving...'),
                          ],
                        )
                        : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.save),
                            SizedBox(width: 8),
                            Text('Save Card'),
                          ],
                        ),
              ),
            ],

            // Display raw text section
            const SizedBox(height: 24),
            _buildRawTextSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey[50],
        suffixIcon:
            controller.text.isNotEmpty
                ? IconButton(
                  onPressed: () {
                    controller.clear();
                  },
                  icon: const Icon(Icons.clear, size: 18),
                  tooltip: 'Clear',
                )
                : null,
      ),
    );
  }

  Widget _buildRawTextSection() {
    return ExpansionTile(
      leading: const Icon(Icons.text_fields),
      title: const Text('Raw Extracted Text'),
      subtitle: Text('${widget.card.rawText.length} characters'),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: SelectableText(
            widget.card.rawText.isNotEmpty
                ? widget.card.rawText
                : 'No raw text available',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'This is the original text extracted from the image. You can use this as reference when editing the fields above.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
