import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/rendez_vous_service.dart';
import '../../services/medecin_service.dart';

class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key});

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  List<dynamic> _rendezVous = [];
  List<dynamic> _medecins = [];
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();
  int? _selectedMedecinId;
  String _searchPatient = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    final rdvService = RendezVousService(auth.token!);
    final medecinService = MedecinService(auth.token!);

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final result = await rdvService.getMesRendezVous(date: dateStr);
    final medecins = await medecinService.getMedecins();

    setState(() {
      _rendezVous = result['data'] ?? [];
      _medecins = medecins;
      _isLoading = false;
    });
  }

  List<dynamic> get _filteredRendezVous {
    return _rendezVous.where((rdv) {
      bool matchMedecin = true;
      bool matchPatient = true;

      if (_selectedMedecinId != null) {
        matchMedecin = rdv['medecin_id'] == _selectedMedecinId;
      }

      if (_searchPatient.isNotEmpty) {
        final patient = rdv['patient'];
        final user = patient?['user'];
        final nomComplet = '${user?['prenom'] ?? ''} ${user?['nom'] ?? ''}'.toLowerCase();
        matchPatient = nomComplet.contains(_searchPatient.toLowerCase());
      }

      return matchMedecin && matchPatient;
    }).toList();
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
      _loadData();
    }
  }

  Future<void> _updateStatut(int id, String statut) async {
    final auth = context.read<AuthProvider>();
    final service = RendezVousService(auth.token!);
    await service.updateRendezVous(rdvId: id, statut: statut);
    _loadData();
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
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planning'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (!mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // En-tête date
          Container(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).colorScheme.primary.withAlpha(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1)));
                    _loadData();
                  },
                ),
                GestureDetector(
                  onTap: _selectDate,
                  child: Text(
                    DateFormat('EEEE d MMMM yyyy', 'fr').format(_selectedDate),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1)));
                    _loadData();
                  },
                ),
              ],
            ),
          ),
          // Filtres
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Recherche patient
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher un patient...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onChanged: (value) => setState(() => _searchPatient = value),
                ),
                const SizedBox(height: 8),
                // Filtre médecin
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Tous'),
                        selected: _selectedMedecinId == null,
                        onSelected: (_) => setState(() => _selectedMedecinId = null),
                      ),
                      const SizedBox(width: 8),
                      ..._medecins.map((m) {
                        final user = m['user'];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text('Dr ${user?['prenom'] ?? ''}'),
                            selected: _selectedMedecinId == m['id'],
                            onSelected: (_) => setState(() {
                              _selectedMedecinId = _selectedMedecinId == m['id'] ? null : m['id'];
                            }),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Compteur
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Text('${_filteredRendezVous.length} rendez-vous', style: const TextStyle(color: Colors.grey)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: _loadData,
                ),
              ],
            ),
          ),
          // Liste
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRendezVous.isEmpty
                ? const Center(child: Text('Aucun rendez-vous', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _filteredRendezVous.length,
              itemBuilder: (context, index) {
                final rdv = _filteredRendezVous[index];
                final patient = rdv['patient'];
                final patientUser = patient?['user'];
                final medecin = rdv['medecin'];
                final medecinUser = medecin?['user'];
                final statut = rdv['statut'] ?? 'Inconnu';

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ExpansionTile(
                    leading: Container(
                      width: 4,
                      height: 60,
                      decoration: BoxDecoration(
                        color: _getStatutColor(statut),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    title: Text(
                      '${patientUser?['prenom'] ?? ''} ${patientUser?['nom'] ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${rdv['heure_debut']} - Dr ${medecinUser?['nom'] ?? ''}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoRow('Patient', '${patientUser?['prenom'] ?? ''} ${patientUser?['nom'] ?? ''}'),
                            _infoRow('Téléphone', patientUser?['telephone'] ?? '-'),
                            _infoRow('Médecin', 'Dr ${medecinUser?['prenom'] ?? ''} ${medecinUser?['nom'] ?? ''}'),
                            _infoRow('Horaire', '${rdv['heure_debut']} - ${rdv['heure_fin']}'),
                            if (rdv['motif'] != null) _infoRow('Motif', rdv['motif']),
                            _infoRow('Statut', statut),
                            const SizedBox(height: 12),
                            if (statut == 'En attente' || statut == 'Confirmé')
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => _updateStatut(rdv['id'], 'Annulé'),
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                    child: const Text('Annuler'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () => _updateStatut(rdv['id'], 'Honoré'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                    child: const Text('Honorer'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text('$label :', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}