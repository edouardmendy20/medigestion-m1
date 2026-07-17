class RendezVous {
  final int id;
  final int patientId;
  final int medecinId;
  final String dateReservation;
  final String heureDebut;
  final String heureFin;
  final String? motif;
  final String statut;
  final Map<String, dynamic>? patient;
  final Map<String, dynamic>? medecin;

  RendezVous({
    required this.id,
    required this.patientId,
    required this.medecinId,
    required this.dateReservation,
    required this.heureDebut,
    required this.heureFin,
    this.motif,
    required this.statut,
    this.patient,
    this.medecin,
  });

  factory RendezVous.fromJson(Map<String, dynamic> json) {
    return RendezVous(
      id: json['id'],
      patientId: json['patient_id'],
      medecinId: json['medecin_id'],
      dateReservation: json['date_reservation'],
      heureDebut: json['heure_debut'],
      heureFin: json['heure_fin'],
      motif: json['motif'],
      statut: json['statut'],
      patient: json['patient'],
      medecin: json['medecin'],
    );
  }
}