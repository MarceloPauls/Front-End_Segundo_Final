import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/sesion_gimnasio.dart';
import '../models/rango_horario.dart';
import '../models/orientador.dart';

import '../services/sesion_service.dart';
import '../services/horario_service.dart';
import '../services/orientadores_service.dart'; 

class SesionesScreen extends StatefulWidget {
  const SesionesScreen({super.key});

  @override
  State<SesionesScreen> createState() => _SesionesScreenState();
}

class _SesionesScreenState extends State<SesionesScreen> {
  // Variables para el formulario
  DateTime _fechaSeleccionada = DateTime.now();
  String? _selectedHorarioId;
  List<String> _selectedOrientadoresIds = [];
  final TextEditingController _capacidadController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final sesionService = context.watch<SesionService>();
    final horarioService = context.watch<HorarioService>();
    final orientadorService = context.watch<OrientadorService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Configurar Sesiones')),
      body: Column(
        children: [
          // --- FORMULARIO DE CREACIÓN (Parte Superior) ---
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Crear Nueva Sesión', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  
                  Row(
                    children: [
                      Text("Fecha: ${DateFormat('dd/MM/yyyy').format(_fechaSeleccionada)}"),
                      const Spacer(),
                      TextButton(
                        onPressed: _seleccionarFecha,
                        child: const Text('Cambiar Fecha'),
                      ),
                    ],
                  ),

                  DropdownButtonFormField<String>(
                    initialValue: _selectedHorarioId,
                    hint: const Text('Seleccionar Horario'),
                    items: horarioService.horarios.map((h) {
                      return DropdownMenuItem(value: h.id, child: Text(h.formato));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedHorarioId = val),
                  ),

                  const SizedBox(height: 16),
                  const Text("Orientadores:", style: TextStyle(fontWeight: FontWeight.bold)),
                  
                  InkWell(
                    onTap: () => _mostrarSelectorOrientadores(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _selectedOrientadoresIds.isEmpty
                                  ? 'Toque para seleccionar...'
                                  : '${_selectedOrientadoresIds.length} seleccionados',
                              style: TextStyle(
                                color: _selectedOrientadoresIds.isEmpty ? Colors.grey[600] : Colors.black,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _capacidadController,
                    decoration: const InputDecoration(labelText: 'Capacidad Máxima'),
                    keyboardType: TextInputType.number, // Muestra teclado numérico
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly // Bloquea letras y símbolos
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => _crearSesion(context),
                    child: const Text('Crear Sesión'),
                  ),
                ],
              ),
            ),
          ),

          const Divider(),

          // --- LISTA DE SESIONES CREADAS ---
          Expanded(
            child: ListView.builder(
              itemCount: sesionService.sesiones.length,
              itemBuilder: (ctx, i) {
                final sesion = sesionService.sesiones[i];
                final horario = horarioService.horarios.firstWhere((h) => h.id == sesion.idHorario, orElse: () => RangoHorario(id: '0', horaInicio: '?', horaFin: '?'));
                final nombresOrientadores = sesion.idsOrientadores.map((id) {
                  return orientadorService.orientadores
                      .firstWhere((o) => o.idOrientadores == id, orElse: () => Orientador(idOrientadores: '0', nombre: '?'))
                      .nombre;
                }).join(', ');

                return ListTile(
                  title: Text('${DateFormat('dd/MM').format(sesion.fecha)} - ${horario.formato}'),
                  subtitle: Text('Orientadores: $nombresOrientadores\nCupo: ${sesion.idsUsuariosInscritos.length} / ${sesion.capacidadMaxima}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => sesionService.eliminarSesion(sesion.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _fechaSeleccionada = picked);
  }


  int _horaAMinutos(String hora) {
    final partes = hora.split(':');
    return int.parse(partes[0]) * 60 + int.parse(partes[1]);
  }

  void _crearSesion(BuildContext context) {
    if (_selectedHorarioId == null ||
        _selectedOrientadoresIds.isEmpty || 
        _capacidadController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Complete todos los campos')));
      return;
    }

    final sesionService = context.read<SesionService>();
    final horarioService = context.read<HorarioService>();

    final horarioNuevo = horarioService.horarios.firstWhere((h) => h.id == _selectedHorarioId);
    final inicioNuevo = _horaAMinutos(horarioNuevo.horaInicio);
    final finNuevo = _horaAMinutos(horarioNuevo.horaFin);

    for (var sesionExistente in sesionService.sesiones) {

      final fechaE = sesionExistente.fecha;
      final fechaN = _fechaSeleccionada;
      final esMismoDia = fechaE.year == fechaN.year && 
                         fechaE.month == fechaN.month && 
                         fechaE.day == fechaN.day;
      
      if (!esMismoDia) continue;

      final orientadoresEnConflicto = _selectedOrientadoresIds
          .where((idNuevo) => sesionExistente.idsOrientadores.contains(idNuevo))
          .toList();

      if (orientadoresEnConflicto.isEmpty) continue; // No comparten profes, todo bien.

      // C. Verificar Solapamiento de Horas
      try {
        final horarioExistente = horarioService.horarios.firstWhere((h) => h.id == sesionExistente.idHorario);
        final inicioExistente = _horaAMinutos(horarioExistente.horaInicio);
        final finExistente = _horaAMinutos(horarioExistente.horaFin);

        if (inicioNuevo < finExistente && inicioExistente < finNuevo) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Conflicto: Uno o más orientadores ya tienen clase de ${horarioExistente.horaInicio} a ${horarioExistente.horaFin}'),
            backgroundColor: Colors.red,
          ));
          return;
        }
      } catch (e) { continue; }
    }

    final nuevaSesion = SesionGimnasio(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fecha: _fechaSeleccionada,
      idHorario: _selectedHorarioId!,
      idsOrientadores: _selectedOrientadoresIds,
      capacidadMaxima: int.parse(_capacidadController.text),
      idsUsuariosInscritos: [],
    );

    sesionService.agregarSesion(nuevaSesion);

    setState(() {
      _selectedHorarioId = null;
      _selectedOrientadoresIds = [];
      _capacidadController.clear();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sesión creada exitosamente')),
    );
  }

  void _mostrarSelectorOrientadores(BuildContext context) {
    final orientadorService = context.read<OrientadorService>();
    
    showDialog(
      context: context,
      builder: (ctx) {
        List<String> tempSelected = List.from(_selectedOrientadoresIds);
        
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Seleccionar Orientadores'),
              content: SingleChildScrollView(
                child: ListBody(
                  children: orientadorService.orientadores.map((orientador) {
                    final estaSeleccionado = tempSelected.contains(orientador.idOrientadores);
                    return CheckboxListTile(
                      title: Text(orientador.nombre),
                      value: estaSeleccionado,
                      onChanged: (bool? value) {
                        setStateDialog(() {
                          if (value == true) {
                            tempSelected.add(orientador.idOrientadores);
                          } else {
                            tempSelected.remove(orientador.idOrientadores);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Guardamos la selección en la pantalla principal
                    setState(() {
                      _selectedOrientadoresIds = tempSelected;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Aceptar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}