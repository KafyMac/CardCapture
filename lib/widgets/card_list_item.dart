import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cardcapture/models/visiting_card_model.dart';

class CardListItem extends StatelessWidget {
  final VisitingCardModel card;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const CardListItem({
    super.key,
    required this.card,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Avatar or image preview
              _buildAvatar(),

              const SizedBox(width: 16),

              // Card information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      card.name ?? 'Unknown Name',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Company and designation
                    if (card.company != null || card.designation != null) ...[
                      Text(
                        _buildCompanyDesignation(),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Contact info row
                    Row(
                      children: [
                        if (card.phoneNumber != null) ...[
                          Icon(Icons.phone, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              card.phoneNumber!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],

                        if (card.phoneNumber != null && card.email != null) ...[
                          const SizedBox(width: 12),
                          Container(
                            width: 1,
                            height: 12,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 12),
                        ],

                        if (card.email != null) ...[
                          Icon(Icons.email, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              card.email!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Date and status
                    Row(
                      children: [
                        Text(
                          _formatDate(card.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                        const Spacer(),
                        _buildStatusChips(),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder:
                    (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                child: Icon(Icons.more_vert, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    // Try to show image thumbnail if available
    if (card.imagePath.isNotEmpty && File(card.imagePath).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(card.imagePath),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
        ),
      );
    }

    // Fallback to initial avatar
    final initial =
        (card.name?.isNotEmpty == true)
            ? card.name!.substring(0, 1).toUpperCase()
            : (card.company?.isNotEmpty == true)
            ? card.company!.substring(0, 1).toUpperCase()
            : '?';

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: _getAvatarColor(initial),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Color _getAvatarColor(String initial) {
    // Simple color generation based on initial
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];

    final index = initial.codeUnitAt(0) % colors.length;
    return colors[index];
  }

  String _buildCompanyDesignation() {
    if (card.company != null && card.designation != null) {
      return '${card.designation} at ${card.company}';
    } else if (card.company != null) {
      return card.company!;
    } else if (card.designation != null) {
      return card.designation!;
    }
    return '';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '${difference}d ago';
    } else if (difference < 30) {
      final weeks = (difference / 7).floor();
      return '${weeks}w ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildStatusChips() {
    final chips = <Widget>[];

    // Add chips based on available data
    int infoCount = 0;
    if (card.name != null) infoCount++;
    if (card.phoneNumber != null) infoCount++;
    if (card.email != null) infoCount++;
    if (card.company != null) infoCount++;
    if (card.designation != null) infoCount++;
    if (card.address != null) infoCount++;
    if (card.website != null) infoCount++;

    Color chipColor;
    String chipText;

    if (infoCount >= 5) {
      chipColor = Colors.green;
      chipText = 'Complete';
    } else if (infoCount >= 3) {
      chipColor = Colors.orange;
      chipText = 'Good';
    } else {
      chipColor = Colors.red;
      chipText = 'Basic';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Text(
        chipText,
        style: TextStyle(
          fontSize: 10,
          color: chipColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
