import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/patient/patient_home.dart';
import 'screens/medecin/medecin_home.dart';
import 'screens/secretaire/planning_screen.dart';
import 'screens/admin/dashboard_screen.dart'; // Import Admin en place

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ajout du await requis pour l'initialisation asynchrone des locales
  await initializeDateFormatting('fr', null);
  runApp(const MediGestionApp());
}

class MediGestionApp extends StatelessWidget {
  const MediGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider()..init(),
      child: MaterialApp(
        title: 'MediGestion',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/patient-home': (context) => const PatientHome(),
          '/medecin-home': (context) => const MedecinHome(),
          '/secretaire-home': (context) => const PlanningScreen(),
          '/admin-home': (context) => const DashboardScreen(), // Nouvelle route Admin ajoutée
        },
      ),
    );
  }
}

// SplashScreen : vérifie l'authentification et redirige
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    await auth.init();

    if (!mounted) return;

    if (auth.isLoggedIn) {
      _redirectByRole(auth.role!);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  // Redirection modifiée pour séparer Admin et Secretaire
  void _redirectByRole(String role) {
    switch (role) {
      case 'Admin':
        Navigator.pushReplacementNamed(context, '/admin-home');
        break;
      case 'Secretaire':
        Navigator.pushReplacementNamed(context, '/secretaire-home');
        break;
      case 'Medecin':
        Navigator.pushReplacementNamed(context, '/medecin-home');
        break;
      case 'Patient':
        Navigator.pushReplacementNamed(context, '/patient-home');
        break;
      default:
        Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_hospital,
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'MediGestion',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Système de Gestion Hospitalière',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}