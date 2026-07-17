class ApiConfig {
  // Changez l'IP selon votre configuration
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  // 10.0.2.2 = localhost pour l'émulateur Android
  // Pour un appareil réel, utilisez l'IP de votre PC

  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String profile = '$baseUrl/profile';
  static const String logout = '$baseUrl/logout';

  static const String medecins = '$baseUrl/medecins';
  static const String specialites = '$baseUrl/specialites';
  static const String rendezVous = '$baseUrl/rendez-vous';
  static const String disponibilites = '$baseUrl/disponibilites';

  static String creneauxLibres(int medecinId, String date) =>
      '$baseUrl/creneaux-libres?medecin_id=$medecinId&date=$date';
}