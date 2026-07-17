import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/rendez_vous_service.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  List<dynamic> _rendezVous = [];
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadRendezVous();
  }

  Future<void> _loadRendezVous() async {
    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    final service = RendezVousService(auth.token!);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final result = await service.getMesRendezVous(date: dateStr);

    setState(() {
      _rendezVous = result['data'] ?? [];
      _isLoading = false;
    });
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );

    if (date != null && date != _selectedDate) {
      setState(() => _selectedDate = date);
      _loadRendezVous();
    }
  }

  Future<void> _updateStatut(int id, String statut) async {
    final auth = context.read<AuthProvider>();
    final service = RendezVousService(auth.token!);
    await service.updateRendezVous(rdvId: id, statut: statut);
    _loadRendezVous();
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'Confirmé': return Colors.green;
      case 'En attente': return Colors.orange;
      case 'Honoré': return Colors.blue;
      case 'Annulé': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // En-tête date
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primary.withAlpha(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1)));
                  _loadRendezVous();
                },
              ),
              GestureDetector(
                onTap: _selectDate,
                child: Column(
                  children: [
                    Text(
                      DateFormat('EEEE', 'fr').format(_selectedDate),
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('d MMMM yyyy', 'fr').format(_selectedDate),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1)));
                  _loadRendezVous();
                },
              ),
            ],
          ),
        ),
        // Compteur
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${_rendezVous.length} rendez-vous',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        // Liste RDV
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _rendezVous.isEmpty
              ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aucun rendez-vous', style: TextStyle(color: Colors.grey)),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _rendezVous.length,
            itemBuilder: (context, index) {
              final rdv = _rendezVous[index];
              final patient = rdv['patient'];
              final patientUser = patient?['user'];
              final statut = rdv['statut'] ?? 'Inconnu';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatutColor(statut).withAlpha(30),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(statut, style: TextStyle(color: _getStatutColor(statut), fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                          const SizedBox(width: 8),
                          Text('${rdv['heure_debut']} - ${rdv['heure_fin']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (statut == 'Confirmé' || statut == 'En attente')
                            PopupMenuButton<String>(
                              onSelected: (value) => _updateStatut(rdv['id'], value),
                              itemBuilder: (context) => [
                                const PopupMenuItem(value: 'Honoré', child: Text('Marquer Honoré')),
                                const PopupMenuItem(value: 'Annulé', child: Text('Annuler', style: TextStyle(color: Colors.red))),
                              ],
                              icon: const Icon(Icons.more_vert),
                            ),
                        ],
                      ),
                      const Divider(),
                      Text(
                        '${patientUser?['prenom'] ?? ''} ${patientUser?['nom'] ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(patientUser?['telephone'] ?? '', style: const TextStyle(color: Colors.grey)),
                      if (rdv['motif'] != null) ...[
                        const SizedBox(height: 8),
                        Text('Motif : ${rdv['motif']}', style: const TextStyle(fontStyle: FontStyle.italic)),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}