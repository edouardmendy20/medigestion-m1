import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/creneau_service.dart';
import '../../services/rendez_vous_service.dart';

class ReservationScreen extends StatefulWidget {
  final Map<String, dynamic> medecin;

  const ReservationScreen({super.key, required this.medecin});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  List<dynamic> _creneaux = [];
  bool _isLoadingCreneaux = false;
  bool _isReserving = false;
  String? _selectedCreneau;
  final _motifController = TextEditingController();

  Map<String, dynamic> get medecin => widget.medecin;
  String get medecinNom => 'Dr ${medecin['user']?['prenom'] ?? ''} ${medecin['user']?['nom'] ?? ''}';

  @override
  void initState() {
    super.initState();
    _loadCreneaux();
  }

  @override
  void dispose() {
    _motifController.dispose();
    super.dispose();
  }

  Future<void> _loadCreneaux() async {
    setState(() {
      _isLoadingCreneaux = true;
      _selectedCreneau = null;
    });

    final auth = context.read<AuthProvider>();
    final service = CreneauService(auth.token!);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final result = await service.getCreneauxLibres(
      medecinId: medecin['id'],
      date: dateStr,
    );

    setState(() {
      _creneaux = result['creneaux'] ?? [];
      _isLoadingCreneaux = false;
    });
  }

  Future<void> _reserver() async {
    if (_selectedCreneau == null) return;

    setState(() => _isReserving = true);

    final auth = context.read<AuthProvider>();
    final service = RendezVousService(auth.token!);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final result = await service.createRendezVous(
      medecinId: medecin['id'],
      date: dateStr,
      heureDebut: _selectedCreneau!,
      motif: _motifController.text.isNotEmpty ? _motifController.text : null,
    );

    setState(() => _isReserving = false);

    if (!mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Rendez-vous réservé !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Erreur de réservation'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );

    if (date != null && date != _selectedDate) {
      setState(() => _selectedDate = date);
      _loadCreneaux();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(medecinNom),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info médecin
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary.withAlpha(25),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    '${medecin['user']?['prenom']?[0] ?? ''}${medecin['user']?['nom']?[0] ?? ''}',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(medecinNom, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(medecin['cabinet'] ?? 'Cabinet non spécifié', style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(medecin['biographie'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Sélecteur de date
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Créneaux du ${DateFormat('EEEE d MMMM yyyy', 'fr').format(_selectedDate)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _selectDate,
                ),
              ],
            ),
          ),
          // Motif
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _motifController,
              decoration: InputDecoration(
                labelText: 'Motif (optionnel)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.notes),
              ),
              maxLines: 2,
            ),
          ),
          const SizedBox(height: 16),
          // Créneaux
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '${_creneaux.length} créneau(x) disponible(s)',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoadingCreneaux
                ? const Center(child: CircularProgressIndicator())
                : _creneaux.isEmpty
                ? const Center(child: Text('Aucun créneau disponible', style: TextStyle(color: Colors.grey, fontSize: 16)))
                : GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _creneaux.length,
              itemBuilder: (context, index) {
                final creneau = _creneaux[index];
                final heure = creneau['heure_debut'];
                final isSelected = _selectedCreneau == heure;

                return GestureDetector(
                  onTap: () => setState(() => _selectedCreneau = heure),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        heure,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Bouton réserver
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: (_selectedCreneau != null && !_isReserving) ? _reserver : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isReserving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Réserver', style: TextStyle(fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}