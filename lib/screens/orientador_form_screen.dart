import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/orientador.dart';
import '../services/orientadores_service.dart';
import '../widgets/boton_principal.dart';

class OrientadorFormScreen extends StatefulWidget {
  // El formulario recibe un vehículo.
  // Si es 'null', estamos creando uno nuevo.
  // Si no es 'null', estamos editando uno existente.
  final Orientador? orientadores;

  const OrientadorFormScreen({super.key, required this.orientadores});

  @override
  State<OrientadorFormScreen> createState() => _OrientadorFormScreenState();
}

class _OrientadorFormScreenState extends State<OrientadorFormScreen> {
  // Clave para validar el formulario
  final _formKey = GlobalKey<FormState>();

  // Controladores para los campos de texto
  late TextEditingController _nombreController;



  bool _esModoEdicion = false;

  @override
  void initState() {
    super.initState();

    _esModoEdicion = widget.orientadores != null;

    // Inicializamos los controladores
    _nombreController = TextEditingController(text: _esModoEdicion ? widget.orientadores!.nombre : '');
    
  }

  @override
  void dispose() {
    // Limpiamos los controladores
    _nombreController.dispose();
    super.dispose();
  }

  void _guardarFormulario() {
    // Validamos el formulario
    if (_formKey.currentState!.validate()) {
      final orientadorService = context.read<OrientadorService>();

      final orientadores = Orientador(
        idOrientadores: _esModoEdicion ? widget.orientadores!.idOrientadores : DateTime.now().millisecondsSinceEpoch.toString(),
        nombre: _nombreController.text,
      );

      if (_esModoEdicion) {
        orientadorService.modificarOrientadores(orientadores);
      } else {
        orientadorService.agregarOrientadores(orientadores);
      }

      // Regresamos a la pantalla anterior (la lista)
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esModoEdicion ? 'Editar Vehículo' : 'Nuevo Vehículo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView( // Para evitar overflow si el teclado aparece
            child: Column(
              children: [
                // --- CAMPO MARCA ---
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Marca'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingrese una marca';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // --- BOTÓN GUARDAR ---
                BotonPrincipal(
                  texto: 'Guardar',
                  onPressed: _guardarFormulario,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}