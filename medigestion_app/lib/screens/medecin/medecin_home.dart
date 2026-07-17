import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'agenda_screen.dart';
import 'disponibilites_screen.dart';

class MedecinHome extends StatefulWidget {
  const MedecinHome({super.key});

  @override
  State<MedecinHome> createState() => _MedecinHomeState();
}

class _MedecinHomeState extends State<MedecinHome> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AgendaScreen(),
    const DisponibilitesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MediGestion - Médecin'),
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
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Agenda'),
          NavigationDestination(icon: Icon(Icons.schedule), label: 'Disponibilités'),
        ],
      ),
    );
  }
}