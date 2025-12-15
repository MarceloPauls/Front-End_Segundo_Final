class RangoHorario {
  final String id;
  final String horaInicio;
  final String horaFin;

  RangoHorario({
    required this.id,
    required this.horaInicio,
    required this.horaFin,
  });

  // Para mostrarlo bonito en los dropdowns luego
  String get formato => '$horaInicio - $horaFin';
}