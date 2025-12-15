import 'package:flutter/material.dart';
import '../models/rango_horario.dart';

class HorarioService extends ChangeNotifier {
  final List<RangoHorario> _horarios = [
    // Datos de prueba iniciales
    RangoHorario(id: '1', horaInicio: '08:00', horaFin: '09:00'),
    RangoHorario(id: '2', horaInicio: '09:00', horaFin: '10:00'),
    RangoHorario(id: '3', horaInicio: '10:00', horaFin: '11:00'),
  ];

  List<RangoHorario> get horarios => _horarios;

  void agregarHorario(RangoHorario horario) {
    _horarios.add(horario);
    notifyListeners();
  }

  void eliminarHorario(String id) {
    _horarios.removeWhere((h) => h.id == id);
    notifyListeners();
  }
  void editarHorario(RangoHorario horarioEditado) {
    final index = _horarios.indexWhere((h) => h.id == horarioEditado.id);
    if (index != -1) {
      _horarios[index] = horarioEditado; // Reemplazamos el viejo por el nuevo
      notifyListeners();
    }
  }
}