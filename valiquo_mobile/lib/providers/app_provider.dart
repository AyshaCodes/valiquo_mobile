import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/consultation.dart';
import '../models/question_result.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  User? _user;
  bool _isLoading = false;
  String _errorMessage = '';
  List<Consultation> _consultations = [];
  QuestionResult? _currentResult;
  List<ChatMessage> _chatMessages = [];
  String? _conversationId;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<Consultation> get consultations => _consultations;
  QuestionResult? get currentResult => _currentResult;
  List<ChatMessage> get chatMessages => _chatMessages;
  bool get isLoggedIn => _user != null;

  // Load saved user on app startup
  Future<void> loadSavedUser() async {
    final userData = await _storageService.getUser();
    if (userData != null) {
      _user = User.fromJson(userData);
      await loadConsultations();
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = '';

    try {
      final response = await _apiService.login(
        email: email,
        password: password,
      );

      if (response['success'] == true) {
        _user = User.fromJson(response['user']);
        // Save user to storage
        await _storageService.saveUser(response['user']);
        await loadConsultations();
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Erreur de connexion';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur de connexion';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String city,
  }) async {
    _setLoading(true);
    _errorMessage = '';

    try {
      final response = await _apiService.register(
        name: name,
        email: email,
        password: password,
        city: city,
      );

      if (response['success'] == true) {
        _user = User.fromJson(response['user']);
        // Save user to storage
        await _storageService.saveUser(response['user']);
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Erreur lors de l\'inscription';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'inscription';
      _setLoading(false);
      return false;
    }
  }

  void logout() {
    _user = null;
    _consultations = [];
    _currentResult = null;
    _chatMessages = [];
    _conversationId = null;
    // Clear saved data
    _storageService.clearAll();
    notifyListeners();
  }

  Future<void> loadConsultations() async {
    try {
      final data = await _apiService.getRecentConsultations();
      _consultations = data.map((c) => Consultation.fromJson(c)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading consultations: $e');
    }
  }

  Future<void> askQuestion(String question, String theme, String city) async {
    _setLoading(true);
    _errorMessage = '';

    try {
      final response = await _apiService.askQuestion(
        question: question,
        theme: theme,
        city: city,
      );

      if (response['success'] == true) {
        _currentResult = QuestionResult.fromJson(response['response']);
      } else {
        _errorMessage = response['message'] ?? 'Erreur lors de l\'analyse';
      }
      _setLoading(false);
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'analyse: $e';
      _setLoading(false);
    }
  }

  void clearResult() {
    _currentResult = null;
    notifyListeners();
  }

  Future<void> sendChatMessage(String message) async {
    _chatMessages.add(ChatMessage(content: message, isUser: true));
    notifyListeners();

    try {
      final response = await _apiService.getChatResponse(
        message: message,
        conversationId: _conversationId,
      );

      if (response['success'] == true) {
        _conversationId = response['conversation_id'];
        _chatMessages.add(ChatMessage(
          content: response['response'],
          isUser: false,
        ));
      }
      notifyListeners();
    } catch (e) {
      _chatMessages.add(ChatMessage(
        content: 'Désolé, une erreur est survenue. Veuillez réessayer.',
        isUser: false,
      ));
      notifyListeners();
    }
  }

  void clearChat() {
    _chatMessages = [];
    _conversationId = null;
    notifyListeners();
  }
}
