import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/medecin_service.dart';
import 'fiche_medecin_screen.dart';
import 'reservation_screen.dart';

class RechercheMedecinScreen extends StatefulWidget {
  const RechercheMedecinScreen({super.key});

  @override
  State<RechercheMedecinScreen> createState() => _RechercheMedecinScreenState();
}

class _RechercheMedecinScreenState extends State<RechercheMedecinScreen> {
  List<dynamic> _medecins = [];
  List<dynamic> _specialites = [];
  bool _isLoading = true;
  String? _selectedSpecialite;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    final service = MedecinService(auth.token!);

    final medecins = await service.getMedecins();
    final specialites = await service.getSpecialites();

    setState(() {
      _medecins = medecins;
      _specialites = specialites;
      _isLoading = false;
    });
  }

  List<dynamic> get _filteredMedecins {
    return _medecins.where((m) {
      final user = m['user'];
      final nomComplet = '${user?['prenom'] ?? ''} ${user?['nom'] ?? ''}'.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty || nomComplet.contains(_searchQuery.toLowerCase());

      bool matchesSpecialite = true;
      if (_selectedSpecialite != null) {
        final specialitesMedecin = m['specialites'] as List<dynamic>? ?? [];
        matchesSpecialite = specialitesMedecin.any((s) => s['id'].toString() == _selectedSpecialite);
      }

      return matchesSearch && matchesSpecialite;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Rechercher un médecin...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Tous'),
                      selected: _selectedSpecialite == null,
                      onSelected: (_) => setState(() => _selectedSpecialite = null),
                    ),
                    const SizedBox(width: 8),
                    ...(_specialites.map((s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(s['libelle']),
                        selected: _selectedSpecialite == s['id'].toString(),
                        onSelected: (_) => setState(() {
                          _selectedSpecialite = _selectedSpecialite == s['id'].toString()
                              ? null
                              : s['id'].toString();
                        }),
                      ),
                    ))),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredMedecins.isEmpty
              ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aucun médecin trouvé', style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filteredMedecins.length,
            itemBuilder: (context, index) {
              final medecin = _filteredMedecins[index];
              final user = medecin['user'];
              final specialites = medecin['specialites'] as List<dynamic>? ?? [];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      '${user?['prenom']?[0] ?? ''}${user?['nom']?[0] ?? ''}',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    'Dr ${user?['prenom'] ?? ''} ${user?['nom'] ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(medecin['cabinet'] ?? 'Cabinet non spécifié'),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        children: specialites.map<Widget>((s) => Chip(
                          label: Text(s['libelle'], style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        )).toList(),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.info_outline),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FicheMedecinScreen(medecin: medecin),
                            ),
                          );
                        },
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReservationScreen(medecin: medecin),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}