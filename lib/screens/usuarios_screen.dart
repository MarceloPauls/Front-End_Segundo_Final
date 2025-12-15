import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/usuario.dart';
import '../services/usuario_service.dart';
import '../widgets/dialogo_confirmacion.dart';
import 'usuario_form_screen.dart'; 

// Usamos StatefulWidget para el filtro
class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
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
    // OBTENER EL SERVICIO
    final usuarioService = context.watch<UsuarioService>();

    // APLICAR EL FILTRO
    final List<Usuario> usuariosFiltrados =
        usuarioService.usuarios.where((usuario) {
      if (_filtro.isEmpty) {
        return true;
      }
      final nombre = usuario.nombre.toLowerCase();
      final apellido = usuario.apellido.toLowerCase();
      final documento = usuario.documento.toLowerCase();
      
      return nombre.contains(_filtro) ||
             apellido.contains(_filtro) || 
             documento.contains(_filtro);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrar usuarios'),
      ),
      body: Column(
        children: [
          // --- CAMPO DE FILTRO ---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _filtroController,
              decoration: InputDecoration(
                labelText: 'Filtrar por nombre, apellido o documento', 
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),

          // --- LISTA DE usuarioS ---
          Expanded(
            child: ListView.builder(
              itemCount: usuariosFiltrados.length,
              itemBuilder: (context, index) {
                final usuario = usuariosFiltrados[index];
                return ListTile(
                  leading: const Icon(Icons.person, size: 40),
                  title: Text(
                    '${usuario.nombre} ${usuario.apellido}', 
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Documento: ${usuario.documento}' '    ' 'id: ${usuario.idusuario}'), 
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- BOTÓN EDITAR ---
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          // Navegamos al formulario en modo "Editar"
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  usuarioFormScreen(usuario: usuario),
                            ),
                          );
                        },
                      ),

                      // --- BOTÓN ELIMINAR ---
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          _mostrarDialogoConfirmacion(context, usuario.idusuario);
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
              builder: (context) => const usuarioFormScreen(usuario: null),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // --- Diálogo de confirmación para eliminar ---
  void _mostrarDialogoConfirmacion(BuildContext context, String idusuario) async {
    final usuarioService = context.read<UsuarioService>();

    final bool? confirmado = await mostrarDialogoDeConfirmacion(
      context,
      titulo: 'Confirmar Eliminación',
      contenido: '¿Estás seguro de que deseas eliminar este usuario?',
    );

    if (confirmado == true) { 
      usuarioService.eliminarusuario(idusuario); 
    }
  }
}