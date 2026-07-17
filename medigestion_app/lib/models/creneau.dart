class Creneau {
  final String heureDebut;
  final String heureFin;

  Creneau({required this.heureDebut, required this.heureFin});

  factory Creneau.fromJson(Map<String, dynamic> json) {
    return Creneau(
      heureDebut: json['heure_debut'],
      heureFin: json['heure_fin'],
    );
  }

  String get label => '$heureDebut - $heureFin';
}