import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class MedecinService {
  final String token;

  MedecinService(this.token);

  // Récupérer tous les médecins
  Future<List<dynamic>> getMedecins() async {
    final response = await http.get(
      Uri.parse(ApiConfig.medecins),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }

  // Récupérer un médecin par ID
  Future<Map<String, dynamic>?> getMedecinById(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.medecins}/$id'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // Récupérer les spécialités
  Future<List<dynamic>> getSpecialites() async {
    final response = await http.get(
      Uri.parse(ApiConfig.specialites),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }

  // Activer/désactiver un médecin
  Future<bool> toggleStatut(int medecinId) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/admin/medecins/$medecinId/toggle-statut'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    return response.statusCode == 200;
  }
}