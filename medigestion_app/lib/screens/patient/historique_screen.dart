import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/rendez_vous_service.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  List<dynamic> _rendezVous = [];
  bool _isLoading = true;
  String _filter = 'tous'; // tous, a_venir, passes

  @override
  void initState() {
    super.initState();
    _loadRendezVous();
  }

  Future<void> _loadRendezVous() async {
    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    final service = RendezVousService(auth.token!);

    String? statut;
    if (_filter == 'a_venir') {
      statut = 'Confirmé';
    }

    final result = await service.getMesRendezVous(statut: statut);

    setState(() {
      _rendezVous = result['data'] ?? [];
      _isLoading = false;
    });
  }

  Future<void> _cancelRendezVous(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler le rendez-vous'),
        content: const Text('Êtes-vous sûr de vouloir annuler ce rendez-vous ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Non')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Oui', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    final auth = context.read<AuthProvider>();
    final service = RendezVousService(auth.token!);
    final result = await service.cancelRendezVous(id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Rendez-vous annulé'),
        backgroundColor: result['success'] ? Colors.green : Colors.red,
      ),
    );

    if (result['success']) {
      _loadRendezVous();
    }
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'Confirmé':
        return Colors.green;
      case 'En attente':
        return Colors.orange;
      case 'Honoré':
        return Colors.blue;
      case 'Annulé':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatutIcon(String statut) {
    switch (statut) {
      case 'Confirmé':
        return Icons.check_circle;
      case 'En attente':
        return Icons.hourglass_empty;
      case 'Honoré':
        return Icons.task_alt;
      case 'Annulé':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filtres
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(child: Text('Mes rendez-vous', style: Theme.of(context).textTheme.titleLarge)),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadRendezVous,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Tous'),
                selected: _filter == 'tous',
                onSelected: (_) { _filter = 'tous'; _loadRendezVous(); },
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('À venir'),
                selected: _filter == 'a_venir',
                onSelected: (_) { _filter = 'a_venir'; _loadRendezVous(); },
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Passés'),
                selected: _filter == 'passes',
                onSelected: (_) { _filter = 'passes'; _loadRendezVous(); },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Liste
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
                Text('Aucun rendez-vous', style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _rendezVous.length,
            itemBuilder: (context, index) {
              final rdv = _rendezVous[index];
              final medecin = rdv['medecin'];
              final medecinUser = medecin?['user'];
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
                          Icon(_getStatutIcon(statut), color: _getStatutColor(statut), size: 20),
                          const SizedBox(width: 8),
                          Text(statut, style: TextStyle(color: _getStatutColor(statut), fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (statut == 'Confirmé' || statut == 'En attente')
                            TextButton(
                              onPressed: () => _cancelRendezVous(rdv['id']),
                              child: const Text('Annuler', style: TextStyle(color: Colors.red)),
                            ),
                        ],
                      ),
                      const Divider(),
                      Text(
                        'Dr ${medecinUser?['prenom'] ?? ''} ${medecinUser?['nom'] ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(medecin?['cabinet'] ?? '', style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('EEEE d MMMM yyyy', 'fr').format(DateTime.parse(rdv['date_reservation'])),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text('${rdv['heure_debut']} - ${rdv['heure_fin']}', style: const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      if (rdv['motif'] != null) ...[
                        const SizedBox(height: 8),
                        Text('Motif : ${rdv['motif']}', style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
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