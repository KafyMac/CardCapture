import 'package:cardcapture/models/visiting_card_model.dart';
import 'package:cardcapture/services/database_service.dart';
import 'package:cardcapture/services/image_service.dart';
import 'package:flutter/material.dart';

enum LoadingState { idle, loading, error }

class SavedCardsViewModel extends ChangeNotifier {
  List<VisitingCardModel> _savedCards = [];
  List<VisitingCardModel> _filteredCards = [];
  LoadingState _loadingState = LoadingState.idle;
  String? _errorMessage;
  String _searchQuery = '';

  // Getters
  List<VisitingCardModel> get savedCards => _filteredCards;
  LoadingState get loadingState => _loadingState;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isEmpty => _savedCards.isEmpty;
  int get totalCards => _savedCards.length;

  /// Initialize and load all saved cards
  Future<void> initialize() async {
    await loadSavedCards();
  }

  /// Load all saved visiting cards from database
  Future<void> loadSavedCards() async {
    try {
      _setLoadingState(LoadingState.loading);

      _savedCards = await DatabaseService.instance.getAllVisitingCards();
      _applySearchFilter();

      _setLoadingState(LoadingState.idle);
    } catch (e) {
      _handleError('Failed to load saved cards: $e');
    }
  }

  /// Delete a visiting card
  Future<bool> deleteCard(int cardId) async {
    try {
      await DatabaseService.instance.deleteVisitingCard(cardId);

      // Remove from local list
      _savedCards.removeWhere((card) => card.id == cardId);
      _applySearchFilter();

      notifyListeners();
      return true;
    } catch (e) {
      _handleError('Failed to delete card: $e');
      return false;
    }
  }

  /// Update a visiting card
  Future<bool> updateCard(VisitingCardModel updatedCard) async {
    try {
      await DatabaseService.instance.updateVisitingCard(updatedCard);

      // Update in local list
      final index = _savedCards.indexWhere((card) => card.id == updatedCard.id);
      if (index != -1) {
        _savedCards[index] = updatedCard;
        _applySearchFilter();
        notifyListeners();
      }

      return true;
    } catch (e) {
      _handleError('Failed to update card: $e');
      return false;
    }
  }

  /// Search cards by name, company, or phone number
  void searchCards(String query) {
    _searchQuery = query.toLowerCase().trim();
    _applySearchFilter();
  }

  /// Clear search filter
  void clearSearch() {
    _searchQuery = '';
    _applySearchFilter();
  }

  /// Apply search filter to cards list
  void _applySearchFilter() {
    if (_searchQuery.isEmpty) {
      _filteredCards = List.from(_savedCards);
    } else {
      _filteredCards =
          _savedCards.where((card) {
            return (card.name?.toLowerCase().contains(_searchQuery) ?? false) ||
                (card.company?.toLowerCase().contains(_searchQuery) ?? false) ||
                (card.phoneNumber?.contains(_searchQuery) ?? false) ||
                (card.email?.toLowerCase().contains(_searchQuery) ?? false) ||
                (card.designation?.toLowerCase().contains(_searchQuery) ??
                    false);
          }).toList();
    }
    notifyListeners();
  }

  /// Get card by ID
  VisitingCardModel? getCardById(int id) {
    try {
      return _savedCards.firstWhere((card) => card.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Delete card image file
  Future<void> deleteCardImage(String imagePath) async {
    try {
      await ImageService.deleteImageFile(imagePath);
    } catch (e) {
      debugPrint('Failed to delete image file: $e');
    }
  }

  /// Get cards by company
  List<VisitingCardModel> getCardsByCompany(String company) {
    return _savedCards
        .where((card) => card.company?.toLowerCase() == company.toLowerCase())
        .toList();
  }

  /// Get recent cards (last 10)
  List<VisitingCardModel> getRecentCards() {
    final sortedCards = List<VisitingCardModel>.from(_savedCards);
    sortedCards.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedCards.take(10).toList();
  }

  /// Get cards with phone numbers
  List<VisitingCardModel> getCardsWithPhoneNumbers() {
    return _savedCards
        .where(
          (card) => card.phoneNumber != null && card.phoneNumber!.isNotEmpty,
        )
        .toList();
  }

  /// Get cards with emails
  List<VisitingCardModel> getCardsWithEmails() {
    return _savedCards
        .where((card) => card.email != null && card.email!.isNotEmpty)
        .toList();
  }

  /// Get unique companies
  List<String> getUniqueCompanies() {
    final companies =
        _savedCards
            .where((card) => card.company != null && card.company!.isNotEmpty)
            .map((card) => card.company!)
            .toSet()
            .toList();
    companies.sort();
    return companies;
  }

  /// Export cards data (basic implementation)
  String exportCardsAsText() {
    final buffer = StringBuffer();
    buffer.writeln('Visiting Cards Export\n');
    buffer.writeln('Generated on: ${DateTime.now()}\n');
    buffer.writeln('Total Cards: ${_savedCards.length}\n');
    buffer.writeln('${'=' * 50}\n');

    for (final card in _savedCards) {
      buffer.writeln('Card ID: ${card.id}');
      if (card.name != null) buffer.writeln('Name: ${card.name}');
      if (card.company != null) buffer.writeln('Company: ${card.company}');
      if (card.designation != null)
        buffer.writeln('Designation: ${card.designation}');
      if (card.phoneNumber != null)
        buffer.writeln('Phone: ${card.phoneNumber}');
      if (card.email != null) buffer.writeln('Email: ${card.email}');
      if (card.website != null) buffer.writeln('Website: ${card.website}');
      if (card.address != null) buffer.writeln('Address: ${card.address}');
      buffer.writeln('Created: ${card.createdAt}');
      buffer.writeln('${'=' * 50}\n');
    }

    return buffer.toString();
  }

  /// Set loading state
  void _setLoadingState(LoadingState state) {
    _loadingState = state;
    notifyListeners();
  }

  /// Handle errors
  void _handleError(String message) {
    _errorMessage = message;
    _setLoadingState(LoadingState.error);
    debugPrint('SavedCardsViewModel Error: $message');
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    if (_loadingState == LoadingState.error) {
      _setLoadingState(LoadingState.idle);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
