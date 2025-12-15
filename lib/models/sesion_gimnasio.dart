class SesionGimnasio {
  final String id;
  final DateTime fecha;
  final String idHorario;    
  final int capacidadMaxima; 
  final List<String> idsOrientadores;
  final List<String> idsUsuariosInscritos; 

  SesionGimnasio({
    required this.id,
    required this.fecha,
    required this.idHorario,
    required this.capacidadMaxima,
    required this.idsOrientadores,
    List<String>? idsUsuariosInscritos, 
  }) : idsUsuariosInscritos = idsUsuariosInscritos ?? [];

  int get lugaresDisponibles => capacidadMaxima - idsUsuariosInscritos.length;
  
  bool get estaLlena => lugaresDisponibles <= 0;
}