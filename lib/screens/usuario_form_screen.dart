import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../models/usuario.dart';
import '../services/usuario_service.dart';
import '../widgets/boton_principal.dart';

class usuarioFormScreen extends StatefulWidget {
  // Si 'usuario' es null, creamos. Si no, editamos.
  final Usuario? usuario;

  const usuarioFormScreen({super.key, required this.usuario});

  @override
  State<usuarioFormScreen> createState() => _usuarioFormScreenState();
}

class _usuarioFormScreenState extends State<usuarioFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores para los campos
  late TextEditingController _nombreController;
  late TextEditingController _apellidoController;
  late TextEditingController _documentoController;

  bool _esModoEdicion = false;

  @override
  void initState() {
    super.initState();

    _esModoEdicion = widget.usuario != null;

    // Inicializamos los controladores con los datos del usuario (si existe)
    _nombreController = TextEditingController(text: _esModoEdicion ? widget.usuario!.nombre : '');
    _apellidoController = TextEditingController(text: _esModoEdicion ? widget.usuario!.apellido : '');
    _documentoController = TextEditingController(text: _esModoEdicion ? widget.usuario!.documento : '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _documentoController.dispose();
    super.dispose();
  }

  void _guardarFormulario() {
    if (_formKey.currentState!.validate()) {
      final usuarioService = context.read<UsuarioService>();

      final usuario = Usuario(
        // Usamos ID existente o creamos uno nuevo
        idusuario: _esModoEdicion ? widget.usuario!.idusuario : DateTime.now().millisecondsSinceEpoch.toString(),
        nombre: _nombreController.text, 
        apellido: _apellidoController.text, 
        documento: _documentoController.text,
      );

      if (_esModoEdicion) {
        usuarioService.modificarusuario(usuario); 
      } else {
        usuarioService.agregarusuario(usuario);
      }

      Navigator.of(context).pop(); // Volver a la lista
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esModoEdicion ? 'Editar usuario' : 'Nuevo usuario'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // --- CAMPO NOMBRE ---
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingrese un nombre';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- CAMPO APELLIDO ---
                TextFormField(
                  controller: _apellidoController,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingrese un apellido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- CAMPO DOCUMENTO ---
                TextFormField(
                  controller: _documentoController,
                  decoration: const InputDecoration(labelText: 'Nº de Documento o Identificación'),
                  
                  // --- AÑADE ESTAS DOS LÍNEAS ---
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  // ---------------------------------

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingrese un documento';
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