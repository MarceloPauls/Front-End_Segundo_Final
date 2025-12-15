import 'package:flutter/material.dart';
import '../models/usuario.dart';

class UsuarioService extends ChangeNotifier {
  
  // Lista en memoria
  final List<Usuario> _usuarios = [
    // Datos de prueba
    Usuario(idusuario: 'c1', nombre: 'Marcelo', apellido: 'Pauls', documento: '5571234'),
    Usuario(idusuario: 'c2', nombre: 'Bruno', apellido: 'Diaz', documento: '9876543'),
    Usuario(idusuario: 'c3', nombre: 'Ana', apellido: 'Gomez', documento: '1234567'),
    Usuario(idusuario: 'c4', nombre: 'Santiago', apellido: 'Peña', documento: '9638527'),
  ];

  List<Usuario> get usuarios => _usuarios;

  void agregarusuario(Usuario usuario) {
    _usuarios.add(usuario);
    notifyListeners();
  }

  void modificarusuario(Usuario usuarioActualizado) {
    final index = _usuarios.indexWhere((c) => c.idusuario == usuarioActualizado.idusuario);
    if (index != -1) {
      _usuarios[index] = usuarioActualizado;
      notifyListeners();
    }
  }

  void eliminarusuario(String idusuario) {
    _usuarios.removeWhere((c) => c.idusuario == idusuario);
    notifyListeners();
  }

  Usuario? getusuarioPorId(String idusuario) {
    try {
      return _usuarios.firstWhere((c) => c.idusuario == idusuario);
    } catch (e) {
      return null;
    }
  }



}