import 'package:flutter/material.dart';
import '../models/orientador.dart';

class OrientadorService extends ChangeNotifier {
  // Lista en memoria 
  final List<Orientador> _orientadores = [
    Orientador(idOrientadores: '1', nombre: 'Juan Perez'),
    Orientador(idOrientadores: '2', nombre: 'Enrique Gonzales'),
    Orientador(idOrientadores: '3', nombre: 'Arnold Schwarzenegger'),
    Orientador(idOrientadores: '4', nombre: 'Chris Hemsworth'),
    Orientador(idOrientadores: '5', nombre: 'Chris Bumstead'),
  ];

  List<Orientador> get orientadores => _orientadores;
  
  // Lógica para el CRUD 
  void agregarOrientadores(Orientador orientador) {
    _orientadores.add(orientador);
    notifyListeners(); // Notifica a los widgets que los datos cambiaron
  }

  void modificarOrientadores(Orientador orientadoresActualizado) {
    final index = _orientadores.indexWhere((v) => v.idOrientadores == orientadoresActualizado.idOrientadores);
    if (index != -1) {
      _orientadores[index] = orientadoresActualizado;
      notifyListeners();
    }
  }

  void eliminarOrientadores(String idOrientadores) {
    _orientadores.removeWhere((v) => v.idOrientadores == idOrientadores);
    notifyListeners();
  }

  Orientador? getOrientadoresPorId(String idOrientadores) {
    try {
      return _orientadores.firstWhere((v) => v.idOrientadores == idOrientadores);
    } catch (e) {
      return null; // No encontrado
    }
  }

}