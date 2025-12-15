import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sesion_service.dart';

import '../models/orientador.dart';
import '../services/orientadores_service.dart';
import 'orientador_form_screen.dart'; 


class OrientadoresScreen extends StatefulWidget {
  const OrientadoresScreen({super.key});

  @override
  State<OrientadoresScreen> createState() => _OrientadoresScreenState();
}

class _OrientadoresScreenState extends State<OrientadoresScreen> {
  final TextEditingController _filtroController = TextEditingController();
  String _filtro = '';

  @override
  void initState() {
    super.initState();
    _filtroController.addListener(() {
      setState(() {
        _filtro = _filtroController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _filtroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orientadorService = context.watch<OrientadorService>();

    final List<Orientador> orientadorsFiltrados =
        orientadorService.orientadores.where((orientador) {
      if (_filtro.isEmpty) {
        return true; 
      }
      final nombre = orientador.nombre.toLowerCase();
      return nombre.contains(_filtro);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrar Vehículos'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _filtroController,
              decoration: InputDecoration(
                labelText: 'Filtrar por nombre o modelo',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),

          ListTile(
            dense: true, 
            title: Text(
              'Vehículo',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700),
            ),
            trailing: Text(
              'Disponible', 
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700),
            ),
          ),
          const Divider(height: 1, thickness: 1), 

          Expanded(
            child: ListView.builder(
              itemCount: orientadorsFiltrados.length,
              itemBuilder: (context, index) {
                final orientador = orientadorsFiltrados[index];
                return ListTile(
                  leading: const Icon(Icons.person, size: 40),
                  title: Text(
                    '${orientador.nombre}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('id: ${orientador.idOrientadores}'), 
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min, // Para que la Row no ocupe toda la línea
                    children: [
                      const SizedBox(width: 10),

                      // --- BOTÓN EDITAR ---
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  OrientadorFormScreen(orientadores: orientador),
                            ),
                          );
                        },
                      ),

                      // --- BOTÓN ELIMINAR ---
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          final sesionService = context.read<SesionService>();
                          
                          final tieneSesionesAsignadas = sesionService.sesiones.any(
                            (s) => s.idsOrientadores.contains(orientador.idOrientadores) 
                          );

                          if (tieneSesionesAsignadas) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Error: No se puede borrar. El orientador tiene sesiones asignadas.'),
                                backgroundColor: Colors.red,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else {
                            context.read<OrientadorService>().eliminarOrientadores(orientador.idOrientadores);
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Orientador eliminado correctamente.')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // --- BOTÓN AÑADIR ---
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const OrientadorFormScreen(orientadores: null),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

}