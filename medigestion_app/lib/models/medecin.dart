class Medecin {
  final int id;
  final int userId;
  final String? cabinet;
  final String? biographie;
  final String? photo;
  final Map<String, dynamic>? user;
  final List<dynamic>? specialites;

  Medecin({
    required this.id,
    required this.userId,
    this.cabinet,
    this.biographie,
    this.photo,
    this.user,
    this.specialites,
  });

  factory Medecin.fromJson(Map<String, dynamic> json) {
    return Medecin(
      id: json['id'],
      userId: json['user_id'],
      cabinet: json['cabinet'],
      biographie: json['biographie'],
      photo: json['photo'],
      user: json['user'],
      specialites: json['specialites'],
    );
  }

  String get nomComplet {
    if (user != null) {
      return 'Dr ${user!['prenom']} ${user!['nom']}';
    }
    return 'Médecin';
  }
}