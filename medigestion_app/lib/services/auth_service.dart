import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthService {
  String? _token;
  Map<String, dynamic>? _user;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _token != null;

  // Enregistrer le token localement
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    _token = token;
  }

  // Charger le token au démarrage
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  // Inscription
  Future<Map<String, dynamic>> register({
    required String nom,
    required String prenom,
    required String email,
    required String telephone,
    required String motDePasse,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.register),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'telephone': telephone,
        'mot_de_passe': motDePasse,
        'mot_de_passe_confirmation': motDePasse,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      await _saveToken(data['token']);
      _user = data['user'];
      return {'success': true, 'user': _user};
    } else {
      return {
        'success': false,
        'message': data['message'] ?? 'Erreur lors de l\'inscription',
        'errors': data['errors'],
      };
    }
  }

  // Connexion
  Future<Map<String, dynamic>> login({
    required String email,
    required String motDePasse,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.login),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'email': email,
        'mot_de_passe': motDePasse,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await _saveToken(data['token']);
      _user = data['user'];
      return {'success': true, 'user': _user};
    } else {
      return {
        'success': false,
        'message': data['message'] ?? 'Identifiants incorrects',
      };
    }
  }

  // Récupérer le profil
  Future<Map<String, dynamic>> getProfile() async {
    if (_token == null) return {'success': false, 'message': 'Non connecté'};

    final response = await http.get(
      Uri.parse(ApiConfig.profile),
      headers: {
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      _user = jsonDecode(response.body);
      return {'success': true, 'user': _user};
    } else {
      return {'success': false, 'message': 'Erreur de chargement du profil'};
    }
  }

  // Déconnexion
  Future<void> logout() async {
    if (_token != null) {
      try {
        await http.post(
          Uri.parse(ApiConfig.logout),
          headers: {'Authorization': 'Bearer $_token'},
        );
      } catch (_) {}
    }
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
}