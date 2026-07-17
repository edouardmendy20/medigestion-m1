import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/creneau_service.dart';

class DisponibilitesScreen extends StatefulWidget {
  const DisponibilitesScreen({super.key});

  @override
  State<DisponibilitesScreen> createState() => _DisponibilitesScreenState();
}

class _DisponibilitesScreenState extends State<DisponibilitesScreen> {
  final List<Map<String, dynamic>> _disponibilites = [];
  bool _isLoading = true;
  bool _isSaving = false;

  final List<String> _jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
  final Map<int, TimeOfDay?> _debutControllers = {};
  final Map<int, TimeOfDay?> _finControllers = {};

  @override
  void initState() {
    super.initState();
    _loadDisponibilites();
  }

  Future<void> _loadDisponibilites() async {
    // Pour l'instant, on initialise avec des dispos vides
    // Idéalement, récupérer depuis l'API les dispos existantes du médecin
    setState(() {
      for (int i = 1; i <= 5; i++) {
        _debutControllers[i] = const TimeOfDay(hour: 8, minute: 0);
        _finControllers[i] = const TimeOfDay(hour: 17, minute: 0);
      }
      _isLoading = false;
    });
  }

  Future<void> _pickTime(int jour, bool isDebut) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isDebut
          ? (_debutControllers[jour] ?? const TimeOfDay(hour: 8, minute: 0))
          : (_finControllers[jour] ?? const TimeOfDay(hour: 17, minute: 0)),
    );

    if (time != null) {
      setState(() {
        if (isDebut) {
          _debutControllers[jour] = time;
        } else {
          _finControllers[jour] = time;
        }
      });
    }
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '--:--';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _saveDisponibilites() async {
    final dispos = <Map<String, dynamic>>[];
    for (int jour = 1; jour <= 5; jour++) {
      final debut = _debutControllers[jour];
      final fin = _finControllers[jour];
      if (debut != null && fin != null) {
        dispos.add({
          'jour_semaine': jour,
          'heure_debut': _formatTime(debut),
          'heure_fin': _formatTime(fin),
        });
      }
    }

    if (dispos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez définir au moins une disponibilité')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final auth = context.read<AuthProvider>();
    // Récupérer l'ID du médecin à partir du profil
    final medecinId = auth.user?['medecin']?['id'] ?? 1;
    final service = CreneauService(auth.token!);
    final result = await service.setDisponibilites(
      medecinId: medecinId,
      disponibilites: dispos,
    );

    setState(() => _isSaving = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['success'] ? 'Disponibilités enregistrées' : (result['message'] ?? 'Erreur')),
        backgroundColor: result['success'] ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mes disponibilités hebdomadaires',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Définissez vos horaires de consultation pour chaque jour',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          ...List.generate(5, (index) {
            final jour = index + 1;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        _jours[jour],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(jour, true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _formatTime(_debutControllers[jour]),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('à', style: TextStyle(color: Colors.grey)),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(jour, false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _formatTime(_finControllers[jour]),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveDisponibilites,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Enregistrer', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}