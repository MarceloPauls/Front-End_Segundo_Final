import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rango_horario.dart';
import '../services/horario_service.dart';

class HorariosScreen extends StatelessWidget {
  const HorariosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final horarioService = context.watch<HorarioService>();
    final horarios = horarioService.horarios;

    void mostrarDialogo({RangoHorario? horarioExistente}) {
      final esEdicion = horarioExistente != null;
      
      final inicioController = TextEditingController(text: esEdicion ? horarioExistente.horaInicio : '');
      final finController = TextEditingController(text: esEdicion ? horarioExistente.horaFin : '');

      Future<void> seleccionarHora(TextEditingController controller) async {
        TimeOfDay horaInicial = const TimeOfDay(hour: 9, minute: 0);
        if (controller.text.isNotEmpty) {
           final partes = controller.text.split(':');
           if (partes.length == 2) {
             horaInicial = TimeOfDay(hour: int.parse(partes[0]), minute: int.parse(partes[1]));
           }
        }

        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: horaInicial,
          builder: (context, child) => MediaQuery(
             data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
             child: child!,
          ),
        );

        if (picked != null) {
          final horaStr = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
          controller.text = horaStr;
        }
      }

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(esEdicion ? 'Editar Horario' : 'Nuevo Rango Horario'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: inicioController,
                decoration: const InputDecoration(labelText: 'Hora Inicio', suffixIcon: Icon(Icons.access_time)),
                readOnly: true,
                onTap: () => seleccionarHora(inicioController),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: finController,
                decoration: const InputDecoration(labelText: 'Hora Fin', suffixIcon: Icon(Icons.access_time)),
                readOnly: true,
                onTap: () => seleccionarHora(finController),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (inicioController.text.isNotEmpty && finController.text.isNotEmpty) {
                  
                  if (esEdicion) {
                    // EDITAR
                    final editado = RangoHorario(
                      id: horarioExistente.id, 
                      horaInicio: inicioController.text,
                      horaFin: finController.text,
                    );
                    context.read<HorarioService>().editarHorario(editado);
                  
                  } else {
                    // CREAR NUEVO
                    final nuevo = RangoHorario(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      horaInicio: inicioController.text,
                      horaFin: finController.text,
                    );
                    context.read<HorarioService>().agregarHorario(nuevo);
                  }
                  
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Administrar Horarios')),
      body: ListView.builder(
        itemCount: horarios.length,
        itemBuilder: (ctx, i) {
          final item = horarios[i];
          return ListTile(
            leading: const Icon(Icons.access_time),
            title: Text(item.formato, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => mostrarDialogo(horarioExistente: item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                     context.read<HorarioService>().eliminarHorario(item.id);
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => mostrarDialogo(), 
        child: const Icon(Icons.add),
      ),
    );
  }
}