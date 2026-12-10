import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const Matematicas360App());
}

class Matematicas360App extends StatelessWidget {
  const Matematicas360App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matemáticas 360',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B55)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final connected = supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Matemáticas 360')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.calculate_rounded, size: 72, color: Color(0xFF176B55)),
          const SizedBox(height: 12),
          Text('Tutorías que te ayudan a avanzar',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
            'Clases individuales de matemáticas para estudiantes de escuela y colegio. '
            'Modalidad virtual o presencial en Quito.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_add_alt_1),
              title: const Text('Registro de estudiante y representante'),
              subtitle: const Text('El representante administra las solicitudes de menores de edad.'),
              onTap: () => _showInfo(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Solicitar una tutoría'),
              subtitle: const Text('Sesiones desde 40 minutos y USD 10.'),
              onTap: () => _showInfo(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.video_call),
              title: const Text('Clases virtuales y presenciales'),
              subtitle: const Text('Presencial en Quito o virtual.'),
              onTap: () => _showInfo(context),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: connected ? Colors.green.shade50 : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(connected
                ? 'Configuración de Supabase detectada. Falta completar y probar los flujos.'
                : 'Proyecto inicial: falta configurar las credenciales públicas de Supabase.'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aviso: esta versión es una base de desarrollo. Aún no procesa pagos reales, '
            'no confirma reservas automáticamente y no incluye videollamadas integradas.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  void _showInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Función en desarrollo'),
        content: const Text(
          'Esta pantalla es una maqueta inicial. El registro, las reservas y los pagos '
          'se conectarán en los siguientes pasos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}
