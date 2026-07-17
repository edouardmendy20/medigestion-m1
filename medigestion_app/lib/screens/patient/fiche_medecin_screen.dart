import 'package:flutter/material.dart';
import 'reservation_screen.dart';

class FicheMedecinScreen extends StatelessWidget {
  final Map<String, dynamic> medecin;

  const FicheMedecinScreen({super.key, required this.medecin});

  @override
  Widget build(BuildContext context) {
    final user = medecin['user'];
    final specialites = medecin['specialites'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('Dr ${user?['prenom'] ?? ''} ${user?['nom'] ?? ''}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Text(
                  '${user?['prenom']?[0] ?? ''}${user?['nom']?[0] ?? ''}',
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Dr ${user?['prenom'] ?? ''} ${user?['nom'] ?? ''}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),

            // Spécialités
            if (specialites.isNotEmpty) ...[
              Text('Spécialités', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: specialites.map<Widget>((s) => Chip(
                  label: Text(s['libelle'] ?? ''),
                  backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(30),
                )).toList(),
              ),
              const SizedBox(height: 24),
            ],

            // Cabinet
            if (medecin['cabinet'] != null) ...[
              Text('Cabinet', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(medecin['cabinet']),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Contact
            if (user?['email'] != null || user?['telephone'] != null) ...[
              Text('Contact', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    if (user?['email'] != null)
                      ListTile(
                        leading: const Icon(Icons.email),
                        title: const Text('Email'),
                        subtitle: Text(user!['email']),
                      ),
                    if (user?['telephone'] != null)
                      ListTile(
                        leading: const Icon(Icons.phone),
                        title: const Text('Téléphone'),
                        subtitle: Text(user!['telephone']),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Biographie
            if (medecin['biographie'] != null && medecin['biographie'].toString().isNotEmpty) ...[
              Text('Biographie', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(medecin['biographie'], style: const TextStyle(fontSize: 15, height: 1.5)),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Bouton réserver
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReservationScreen(medecin: medecin),
                    ),
                  );
                },
                icon: const Icon(Icons.calendar_today),
                label: const Text('Prendre rendez-vous', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}