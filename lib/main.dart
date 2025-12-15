import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/orientadores_service.dart';
import 'services/usuario_service.dart';
import 'services/horario_service.dart';
import 'services/sesion_service.dart';
import 'screens/orientadores_screen.dart';
import 'screens/usuarios_screen.dart'; 
import 'screens/horarios_screen.dart';
import 'screens/sesiones_screen.dart';
import 'screens/inscripciones_screen.dart';



void main() {
  runApp(const AppState());
}

// CONFIGURAR EL PROVIDER
class AppState extends StatelessWidget {
  const AppState({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OrientadorService()),
        ChangeNotifierProvider(create: (_) => UsuarioService()),
        ChangeNotifierProvider(create: (_) => HorarioService()),
        ChangeNotifierProvider(create: (_) => SesionService()),
      ],
      child: const MyApp(),
    );
  }
}

// DEFINIR EL MATERIALAPP Y LAS RUTAS
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Administración de Gimnasio',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false, 

      // PANTALLA INICIAL Y RUTAS DE NAVEGACIÓN
      initialRoute: '/home', 
      routes: {
        '/home': (context) => const HomeScreen(),
        '/horarios': (context) => const HorariosScreen(),
        '/sesiones': (context) => const SesionesScreen(),
        '/orientadores': (context) => const OrientadoresScreen(),
        '/usuarios': (context) => const UsuariosScreen(),
        '/inscripciones': (context) => const InscripcionesScreen(),
      },
    );
  }
}

// PANTALLA PRINCIPAL
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administación de Gimnasio'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            ListTile(
                title: Text('Administración',
                    style: Theme.of(context).textTheme.titleLarge)),
            ElevatedButton.icon(
              icon: const Icon(Icons.supervisor_account_sharp),
              label: const Text('Administrar Orientadores'),
              onPressed: () => Navigator.pushNamed(context, '/orientadores'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.people),
              label: const Text('Administrar usuarios'),
              onPressed: () => Navigator.pushNamed(context, '/usuarios'),
            ),
            const SizedBox(height: 20),
            ListTile(
                title: Text('Operaciones',
                    style: Theme.of(context).textTheme.titleLarge)),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.access_time),
              label: const Text('Horarios'),
              onPressed: () => Navigator.pushNamed(context, '/horarios'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Sesiones'),
              onPressed: () => Navigator.pushNamed(context, '/sesiones'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.note_alt_outlined),
              label: const Text('Inscripciones y Cupos'),
              onPressed: () => Navigator.pushNamed(context, '/inscripciones'),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}