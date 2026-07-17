import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../providers/auth_provider.dart';
import '../../config/api_config.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final auth = context.read<AuthProvider>();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/admin/dashboard'),
        headers: {
          'Authorization': 'Bearer ${auth.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _stats = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Erreur ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats,
          ),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stats == null
          ? Center(child: Text('Erreur: ${_error ?? "Inconnue"}', style: const TextStyle(color: Colors.red)))
          : RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cartes stats globales
              Row(
                children: [
                  _buildStatCard('Total RDV', '${_stats!['total_rdv'] ?? 0}', Icons.calendar_month, Colors.blue),
                  const SizedBox(width: 12),
                  _buildStatCard('Aujourd\'hui', '${_stats!['rdv_du_jour'] ?? 0}', Icons.today, Colors.green),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatCard('Patients', '${_stats!['total_patients'] ?? 0}', Icons.people, Colors.orange),
                  const SizedBox(width: 12),
                  _buildStatCard('Médecins', '${_stats!['total_medecins'] ?? 0}', Icons.medical_services, Colors.purple),
                ],
              ),
              const SizedBox(height: 24),

              // Taux
              Text('Taux', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildTauxCard('Annulation', '${_stats!['taux_annulation'] ?? 0}%', Colors.red)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTauxCard('Honorés', '${_stats!['taux_honores'] ?? 0}%', Colors.green)),
                ],
              ),
              const SizedBox(height: 24),

              // RDV par statut
              Text('Par statut', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatusBadge('Confirmé', _stats!['rdv_confirmes'] ?? 0, Colors.green),
                  const SizedBox(width: 8),
                  _buildStatusBadge('Honoré', _stats!['rdv_honores'] ?? 0, Colors.blue),
                  const SizedBox(width: 8),
                  _buildStatusBadge('Annulé', _stats!['rdv_annules'] ?? 0, Colors.red),
                ],
              ),
              const SizedBox(height: 24),

              // Top médecins
              Text('Top 5 médecins', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...(_stats!['top_medecins'] as List<dynamic>? ?? []).map<Widget>((m) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${m['total_rdv']}')),
                  title: Text('Dr ${m['nom']}'),
                  trailing: Text('${m['total_rdv']} RDV', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTauxCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withAlpha(30),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }
}