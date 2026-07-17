import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class CreneauService {
  final String token;

  CreneauService(this.token);

  // Récupérer les créneaux libres d'un médecin pour une date
  Future<Map<String, dynamic>> getCreneauxLibres({
    required int medecinId,
    required String date,
  }) async {
    final url = ApiConfig.creneauxLibres(medecinId, date);

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'success': true,
        'creneaux': data['creneaux_libres'] ?? [],
        'total': data['total_creneaux'] ?? 0,
        'date': data['date'],
        'jour': data['jour'],
      };
    } else {
      final data = jsonDecode(response.body);
      return {
        'success': false,
        'message': data['message'] ?? 'Erreur de chargement des créneaux',
      };
    }
  }

  // Définir les disponibilités d'un médecin
  Future<Map<String, dynamic>> setDisponibilites({
    required int medecinId,
    required List<Map<String, dynamic>> disponibilites,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.disponibilites),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'medecin_id': medecinId,
        'disponibilites': disponibilites,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'disponibilites': data['disponibilites']};
    } else {
      return {'success': false, 'message': data['message'] ?? 'Erreur'};
    }
  }
}