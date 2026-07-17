import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class RendezVousService {
  final String token;

  RendezVousService(this.token);

  // Récupérer les RDV de l'utilisateur connecté
  Future<Map<String, dynamic>> getMesRendezVous({String? statut, String? date}) async {
    String url = ApiConfig.rendezVous;
    final params = <String, String>{};
    if (statut != null) params['statut'] = statut;
    if (date != null) params['date'] = date;
    if (params.isNotEmpty) {
      url += '?${Uri(queryParameters: params).query}';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {'data': []};
  }

  // Créer un RDV
  Future<Map<String, dynamic>> createRendezVous({
    required int medecinId,
    required String date,
    required String heureDebut,
    String? motif,
    int? patientId,
  }) async {
    final body = <String, dynamic>{
      'medecin_id': medecinId,
      'date_reservation': date,
      'heure_debut': heureDebut,
    };
    if (motif != null) body['motif'] = motif;
    if (patientId != null) body['patient_id'] = patientId;

    final response = await http.post(
      Uri.parse(ApiConfig.rendezVous),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return {'success': true, 'rendez_vous': data['rendez_vous'], 'message': data['message']};
    } else {
      return {'success': false, 'message': data['message'] ?? 'Erreur lors de la réservation'};
    }
  }

  // Modifier un RDV
  Future<Map<String, dynamic>> updateRendezVous({
    required int rdvId,
    String? date,
    String? heureDebut,
    String? motif,
    String? statut,
  }) async {
    final body = <String, dynamic>{};
    if (date != null) body['date_reservation'] = date;
    if (heureDebut != null) body['heure_debut'] = heureDebut;
    if (motif != null) body['motif'] = motif;
    if (statut != null) body['statut'] = statut;

    final response = await http.put(
      Uri.parse('${ApiConfig.rendezVous}/$rdvId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'rendez_vous': data['rendez_vous']};
    } else {
      return {'success': false, 'message': data['message'] ?? 'Erreur'};
    }
  }

  // Annuler un RDV
  Future<Map<String, dynamic>> cancelRendezVous(int rdvId) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.rendezVous}/$rdvId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'message': data['message']};
    } else {
      return {'success': false, 'message': data['message'] ?? 'Erreur'};
    }
  }
}