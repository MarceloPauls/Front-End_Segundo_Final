import 'package:flutter/material.dart';
import '../models/sesion_gimnasio.dart';

class SesionService extends ChangeNotifier {
  final List<SesionGimnasio> _sesiones = [];

  List<SesionGimnasio> get sesiones => _sesiones;

  void agregarSesion(SesionGimnasio sesion) {
    _sesiones.add(sesion);
    notifyListeners();
  }

  void eliminarSesion(String id) {
    _sesiones.removeWhere((s) => s.id == id);
    notifyListeners();
  }


  bool inscribirUsuario(String idSesion, String idUsuario) {
    final index = _sesiones.indexWhere((s) => s.id == idSesion);
    if (index == -1) return false;

    final sesion = _sesiones[index];

    if (sesion.estaLlena) return false; 
    if (sesion.idsUsuariosInscritos.contains(idUsuario)) return false; 


    sesion.idsUsuariosInscritos.add(idUsuario);
    
    notifyListeners();
    return true;
  }
}