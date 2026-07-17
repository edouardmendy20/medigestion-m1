import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  Map<String, dynamic>? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _token != null;
  String? get role => _user?['role'];
  bool get isAdmin => role == 'Admin';
  bool get isMedecin => role == 'Medecin';
  bool get isSecretaire => role == 'Secretaire';
  bool get isPatient => role == 'Patient';

  // Initialisation : charger le token au démarrage
  Future<void> init() async {
    await _authService.loadToken();
    _token = _authService.token;
    if (_token != null) {
      await _loadProfile();
    }
    notifyListeners();
  }

  // Charger le profil
  Future<void> _loadProfile() async {
    final result = await _authService.getProfile();
    if (result['success']) {
      _user = result['user'];
    } else {
      _token = null;
    }
  }

  // Connexion
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.login(email: email, motDePasse: password);

    _isLoading = false;

    if (result['success']) {
      _user = result['user'];
      _token = _authService.token;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Inscription
  Future<bool> register({
    required String nom,
    required String prenom,
    required String email,
    required String telephone,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.register(
      nom: nom,
      prenom: prenom,
      email: email,
      telephone: telephone,
      motDePasse: password,
    );

    _isLoading = false;

    if (result['success']) {
      _user = result['user'];
      _token = _authService.token;
      notifyListeners();
      return true;
    } else {
      _error = result['message'] ?? result['errors']?.toString();
      notifyListeners();
      return false;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _token = null;
    _error = null;
    notifyListeners();
  }

  // Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}