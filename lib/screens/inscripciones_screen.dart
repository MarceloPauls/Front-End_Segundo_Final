import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../services/sesion_service.dart';
import '../services/usuario_service.dart'; 
import '../services/horario_service.dart';
import '../services/orientadores_service.dart';

import '../models/sesion_gimnasio.dart';
import '../models/usuario.dart'; 
import '../models/rango_horario.dart';
import '../models/orientador.dart';

class InscripcionesScreen extends StatelessWidget {
  const InscripcionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sesionService = context.watch<SesionService>();
    final usuarioService = context.watch<UsuarioService>();
    final horarioService = context.watch<HorarioService>();
    final orientadorService = context.watch<OrientadorService>();

    if (sesionService.sesiones.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inscripciones y Cupos')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_today, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No hay sesiones configuradas.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              Text('Vaya a "Configurar Sesiones" para crear una.'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Inscripciones y Cupos')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sesionService.sesiones.length,
        itemBuilder: (ctx, i) {
          final sesion = sesionService.sesiones[i];
          
          final horario = horarioService.horarios.firstWhere(
              (h) => h.id == sesion.idHorario,
              orElse: () => RangoHorario(id: '0', horaInicio: '?', horaFin: '?'));
              
          final nombresOrientadores = sesion.idsOrientadores.map((id) {
            return orientadorService.orientadores
                .firstWhere((o) => o.idOrientadores == id, orElse: () => Orientador(idOrientadores: '0', nombre: 'Sin Asignar'))
                .nombre;
          }).join(', ');

          final fechaStr = DateFormat('dd/MM/yyyy').format(sesion.fecha);
          final cuposDisponibles = sesion.lugaresDisponibles;
          final colorCupo = cuposDisponibles > 0 ? Colors.green : Colors.red;

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile( 
              title: Text('$fechaStr - ${horario.formato}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Orientadores: $nombresOrientadores'),
                  Text(
                    'Cupos: $cuposDisponibles disponibles (Total: ${sesion.capacidadMaxima})',
                    style: TextStyle(color: colorCupo, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              children: [
                if (sesion.idsUsuariosInscritos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No hay alumnos inscritos aún.'),
                  )
                else
                  ...sesion.idsUsuariosInscritos.map((idUser) {
                    final alumno = usuarioService.usuarios.firstWhere(
                        (u) => u.idusuario == idUser,
                        orElse: () => Usuario(idusuario: '0', nombre: '?', apellido: '?', documento: ''));
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text('${alumno.nombre} ${alumno.apellido}'),
                      subtitle: Text(alumno.documento),
                    );
                  }),

                const Divider(),
                
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add_circle),
                    label: const Text('Inscribir Alumno'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cuposDisponibles > 0 ? Colors.blue : Colors.grey,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: cuposDisponibles > 0 
                        ? () => _mostrarDialogoInscripcion(context, sesion, usuarioService)
                        : null, // Deshabilitado si no hay cupo
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  int _horaAMinutos(String hora) {
    final partes = hora.split(':');
    return int.parse(partes[0]) * 60 + int.parse(partes[1]);
  }

  void _mostrarDialogoInscripcion(
      BuildContext context, SesionGimnasio sesionActual, UsuarioService usuarioService) {
    
    
    final usuariosDisponibles = usuarioService.usuarios
        .where((u) => !sesionActual.idsUsuariosInscritos.contains(u.idusuario))
        .toList();

    if (usuariosDisponibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay alumnos disponibles o todos ya están inscritos.')));
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) {
        String? selectedUsuarioId;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Seleccionar Alumno'),
              content: DropdownButtonFormField<String>(
                hint: const Text('Elija un alumno'),
                initialValue: selectedUsuarioId,
                items: usuariosDisponibles.map((u) {
                  return DropdownMenuItem(
                    value: u.idusuario,
                    child: Text('${u.nombre} ${u.apellido}'),
                  );
                }).toList(),
                onChanged: (val) => setState(() => selectedUsuarioId = val),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedUsuarioId == null) return;

                    final sesionService = context.read<SesionService>();
                    final horarioService = context.read<HorarioService>();
                    
                    final horarioActual = horarioService.horarios.firstWhere((h) => h.id == sesionActual.idHorario);
                    final inicioActual = _horaAMinutos(horarioActual.horaInicio);
                    final finActual = _horaAMinutos(horarioActual.horaFin);

                    bool hayConflicto = false;
                    String mensajeConflicto = '';

                    for (var otraSesion in sesionService.sesiones) {
                      if (otraSesion.id == sesionActual.id) continue;

                      if (!otraSesion.idsUsuariosInscritos.contains(selectedUsuarioId)) continue;

                      final fechaE = otraSesion.fecha;
                      final fechaA = sesionActual.fecha;
                      final mismoDia = fechaE.year == fechaA.year && 
                                       fechaE.month == fechaA.month && 
                                       fechaE.day == fechaA.day;
                      if (!mismoDia) continue;

                      try {
                        final otroHorario = horarioService.horarios.firstWhere((h) => h.id == otraSesion.idHorario);
                        final inicioOtro = _horaAMinutos(otroHorario.horaInicio);
                        final finOtro = _horaAMinutos(otroHorario.horaFin);

                        if (inicioActual < finOtro && inicioOtro < finActual) {
                          hayConflicto = true;
                          mensajeConflicto = 'El alumno ya tiene clase de ${otroHorario.horaInicio} a ${otroHorario.horaFin}';
                          break; 
                        }
                      } catch (e) {
                        continue;
                      }
                    }

                    if (hayConflicto) {
                      Navigator.pop(ctx); 
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $mensajeConflicto'), backgroundColor: Colors.red),
                      );
                      return; 
                    }

                    final exito = context.read<SesionService>().inscribirUsuario(sesionActual.id, selectedUsuarioId!);
                    
                    Navigator.pop(ctx);
                    
                    if (exito) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('¡Inscripción exitosa!')));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Error: Cupo lleno o usuario ya inscrito.')));
                    }
                  },
                  child: const Text('Inscribir'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}