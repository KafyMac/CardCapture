import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cardcapture/viewmodels/saved_cards_viewmodel.dart';
import 'package:cardcapture/widgets/card_list_item.dart';
import 'package:cardcapture/views/card_detail_view.dart';

class SavedCardsView extends StatefulWidget {
  const SavedCardsView({super.key});

  @override
  State<SavedCardsView> createState() => _SavedCardsViewState();
}

class _SavedCardsViewState extends State<SavedCardsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<SavedCardsViewModel>(
          builder: (context, viewModel, child) {
            return Text('Saved Cards (${viewModel.totalCards})');
          },
        ),
        actions: [
          Consumer<SavedCardsViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.searchQuery.isNotEmpty) {
                return IconButton(
                  onPressed: () {
                    _searchController.clear();
                    viewModel.clearSearch();
                  },
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear Search',
                );
              }
              return IconButton(
                onPressed: () {
                  _showSearchDialog(context, viewModel);
                },
                icon: const Icon(Icons.search),
                tooltip: 'Search',
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              final viewModel = context.read<SavedCardsViewModel>();
              switch (value) {
                case 'refresh':
                  viewModel.loadSavedCards();
                  break;
                case 'export':
                  _showExportDialog(context, viewModel);
                  break;
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'refresh',
                    child: Row(
                      children: [
                        Icon(Icons.refresh),
                        SizedBox(width: 8),
                        Text('Refresh'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'export',
                    child: Row(
                      children: [
                        Icon(Icons.share),
                        SizedBox(width: 8),
                        Text('Export'),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Consumer<SavedCardsViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.loadingState == LoadingState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.loadingState == LoadingState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    viewModel.errorMessage ?? 'An error occurred',
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      viewModel.loadSavedCards();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (viewModel.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No visiting cards saved yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scan your first visiting card to get started',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (viewModel.savedCards.isEmpty &&
              viewModel.searchQuery.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No cards found',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try searching with different keywords',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _searchController.clear();
                      viewModel.clearSearch();
                    },
                    child: const Text('Clear Search'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Search bar (if searching)
              if (viewModel.searchQuery.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16.0),
                  color: Colors.blue.withOpacity(0.1),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Searching for: "${viewModel.searchQuery}"',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        '${viewModel.savedCards.length} results',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),

              // Cards list
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => viewModel.loadSavedCards(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: viewModel.savedCards.length,
                    itemBuilder: (context, index) {
                      final card = viewModel.savedCards[index];
                      return CardListItem(
                        card: card,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CardDetailView(card: card),
                            ),
                          );
                        },
                        onDelete: () async {
                          final confirmed = await _showDeleteDialog(context);
                          if (confirmed == true) {
                            final success = await viewModel.deleteCard(
                              card.id!,
                            );
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Card deleted successfully'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSearchDialog(BuildContext context, SavedCardsViewModel viewModel) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Search Cards'),
            content: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Enter name, company, phone, or email',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              onSubmitted: (value) {
                Navigator.of(context).pop();
                viewModel.searchCards(value);
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  viewModel.searchCards(_searchController.text);
                },
                child: const Text('Search'),
              ),
            ],
          ),
    );
  }

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Card'),
            content: const Text(
              'Are you sure you want to delete this visiting card?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  void _showExportDialog(BuildContext context, SavedCardsViewModel viewModel) {
    final exportData = viewModel.exportCardsAsText();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Export Cards'),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: SingleChildScrollView(
                child: SelectableText(
                  exportData,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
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
                  // In a real app, you would implement share functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Export feature would be implemented here'),
                    ),
                  );
                  Navigator.of(context).pop();
                },
                child: const Text('Share'),
              ),
            ],
          ),
    );
  }
}
