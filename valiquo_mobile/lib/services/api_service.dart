import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:8000';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // For Flutter web, skip CSRF step and POST directly to /login
      final loginResponse = await _client.post(
        Uri.parse('$baseUrl/login'),
        headers: _headers,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (loginResponse.statusCode != 200 && loginResponse.statusCode != 204) {
        throw Exception('Login failed');
      }

      // Get user data
      final userResponse = await _client.get(
        Uri.parse('$baseUrl/api/user'),
        headers: _headers,
      );

      if (userResponse.statusCode == 200) {
        final userData = jsonDecode(userResponse.body);
        return {
          'success': true,
          'user': userData,
        };
      } else {
        throw Exception('Failed to get user data');
      }
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String city,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    return {
      'success': true,
      'user': {
        'id': 1,
        'name': name,
        'email': email,
        'city': city,
        'consultations_count': 0,
        'questions_count': 0,
        'themes_count': 0,
      },
      'token': 'mock_token_123',
    };
  }

  Future<Map<String, dynamic>> askQuestion({
    required String question,
    required String theme,
    required String city,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/api/consultations'),
        headers: _headers,
        body: jsonEncode({
          'question': question,
          'thematique': theme,
          'ville': city,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        // Laravel API returns 'reponse' field (French spelling)
        // Map it to QuestionResult structure
        return {
          'success': true,
          'response': {
            'question': question,
            'answer': data['reponse'] ?? data['response'] ?? 'Réponse reçue',
            'sources': data['sources'] ?? [],
            'key_points': data['key_points'] ?? data['keyPoints'] ?? [],
          },
        };
      } else {
        // Fallback to mock data if API fails
        print('API returned status ${response.statusCode}, using mock data');
        return _getMockResponse(question, theme);
      }
    } catch (e) {
      // Fallback to mock data on error
      print('API error: $e, using mock data');
      return _getMockResponse(question, theme);
    }
  }

  Map<String, dynamic> _getMockResponse(String question, String theme) {
    return {
      'success': true,
      'response': {
        'question': question,
        'answer': _getMockAnswer(question, theme),
        'sources': ['Code de commerce', 'Loi 17-95', 'Bulletin officiel'],
        'key_points': [
          'Étape 1: Choisir la forme juridique',
          'Étape 2: Réserver le nom commercial',
          'Étape 3: Déposer les statuts',
          'Étape 4: Obtenir l\'identifiant fiscal',
        ],
      },
    };
  }

  Future<Map<String, dynamic>> getChatResponse({
    required String message,
    String? conversationId,
  }) async {
    try {
      String currentConversationId = conversationId ?? '';

      // Step 1: Create conversation if needed
      if (currentConversationId.isEmpty) {
        final createResponse = await _client.post(
          Uri.parse('$baseUrl/api/conversations'),
          headers: _headers,
          body: jsonEncode({
            'titre': 'Nouvelle conversation',
          }),
        );

        if (createResponse.statusCode == 200 || createResponse.statusCode == 201) {
          final data = jsonDecode(createResponse.body);
          currentConversationId = data['id'].toString();
        } else {
          // Fallback to mock response
          print('Failed to create conversation, using mock data');
          return _getMockChatResponse(message, currentConversationId);
        }
      }

      // Step 2: Send message to conversation
      final messageResponse = await _client.post(
        Uri.parse('$baseUrl/api/conversations/$currentConversationId/messages'),
        headers: _headers,
        body: jsonEncode({
          'contenu': message,
          'expediteur': 'user',
        }),
      );

      if (messageResponse.statusCode == 200 || messageResponse.statusCode == 201) {
        final messagesData = jsonDecode(messageResponse.body);
        
        // Find the coach's reply (expediteur: 'coach')
        String coachReply = '';
        if (messagesData is List) {
          for (var msg in messagesData) {
            if (msg['expediteur'] == 'coach') {
              coachReply = msg['contenu'];
              break;
            }
          }
        } else if (messagesData is Map && messagesData['expediteur'] == 'coach') {
          coachReply = messagesData['contenu'];
        }

        return {
          'success': true,
          'response': coachReply.isNotEmpty ? coachReply : 'Réponse reçue',
          'conversation_id': currentConversationId,
        };
      } else {
        // Fallback to mock response
        print('Failed to send message, using mock data');
        return _getMockChatResponse(message, currentConversationId);
      }
    } catch (e) {
      // Fallback to mock response on error
      print('Chat error: $e, using mock data');
      return _getMockChatResponse(message, conversationId);
    }
  }

  Map<String, dynamic> _getMockChatResponse(String message, String? conversationId) {
    return {
      'success': true,
      'response': _getMockChatResponseText(message),
      'conversation_id': conversationId ?? 'mock_conv_1',
    };
  }

  Future<List<Map<String, dynamic>>> getRecentConsultations() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      {
        'id': 1,
        'title': 'Création SARL au Maroc',
        'theme': 'Création d\'entreprise',
        'date': '2024-01-15',
      },
      {
        'id': 2,
        'title': 'Obligations fiscales TVA',
        'theme': 'Fiscalité',
        'date': '2024-01-14',
      },
      {
        'id': 3,
        'title': 'Dépôt de marque OMPIC',
        'theme': 'Procédures OMPIC',
        'date': '2024-01-12',
      },
    ];
  }

  String _getMockAnswer(String question, String theme) {
    if (theme == 'Création d\'entreprise') {
      return 'Pour créer une entreprise au Maroc, vous devez suivre ces étapes:\n\n'
          '1. Choisir la forme juridique (SARL, SA, SNC)\n'
          '2. Réserver le nom commercial\n'
          '3. Rédiger les statuts\n'
          '4. Déposer le capital\n'
          '5. S\'inscrire au Registre de Commerce\n'
          '6. Obtenir l\'identifiant fiscal\n\n'
          'Le coût total estimé est entre 3000-8000 MAD.';
    } else if (theme == 'Fiscalité') {
      return 'Les obligations fiscales principales incluent:\n\n'
          '• IS (Impôt sur les Sociétés): 20-31%\n'
          '• TVA: 10%, 14% ou 20% selon l\'activité\n'
          '• IR (Impôt sur le Revenu) pour les professions libérales\n'
          '• Cotisations CNSS obligatoires\n\n'
          'Les déclarations sont mensuelles ou trimestrielles selon le régime.';
    }
    return 'Voici les informations concernant votre question sur "$theme". '
        'Les réglementations marocaines exigent le respect de plusieurs formalités. '
        'Consultez les textes de loi mentionnés dans les sources.';
  }

  String _getMockChatResponseText(String message) {
    final responses = [
      'Je comprends votre question. Selon la réglementation marocaine, voici ce que vous devez savoir...',
      'C\'est une excellente question! En ce qui concerne le contexte marocain, les étapes sont les suivantes...',
      'Permettez-moi de vous éclairer sur ce point important de la législation marocaine...',
      'D\'après les textes de loi en vigueur au Maroc, voici les informations essentielles...',
    ];
    return '${responses[message.length % responses.length]} '
        'Pour plus de détails, n\'hésitez pas à consulter les textes officiels.';
  }
}
