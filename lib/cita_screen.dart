import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CitaScreen extends StatefulWidget {
  final Map<String, dynamic>? cita;
  final String? id;

  const CitaScreen({super.key, this.cita, this.id});

  @override
  State<CitaScreen> createState() => _CitaScreenState();
}

class _CitaScreenState extends State<CitaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _especialidadController = TextEditingController();
  final _fechaController = TextEditingController();
  final _motivoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Si pasamos una cita existente, rellenamos las casillas automáticamente para MODIFICAR
    if (widget.cita != null) {
      _nombreController.text = widget.cita!['paciente'] ?? '';
      _especialidadController.text = widget.cita!['especialidad'] ?? '';
      _fechaController.text = widget.cita!['fecha'] ?? '';
      _motivoController.text = widget.cita!['motivo'] ?? '';
    }
  }

  void _guardarCita() async {
    if (_formKey.currentState!.validate()) {
      final datos = {
        'paciente': _nombreController.text,
        'especialidad': _especialidadController.text,
        'fecha': _fechaController.text,
        'motivo': _motivoController.text,
      };

      try {
        if (widget.id == null) {
          // GUARDAR UNA NUEVA CITA EN BASE DE DATOS
          await FirebaseFirestore.instance.collection('citas').add(datos);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Cita guardada con éxito!')),
          );
        } else {
          // MODIFICAR UNA CITA QUE YA EXISTÍA
          await FirebaseFirestore.instance.collection('citas').doc(widget.id).update(datos);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Cita modificada con éxito!')),
          );
        }
        Navigator.pop(context); // Cierra la pantalla y regresa al historial
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? 'Nueva Cita' : 'Modificar Cita'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre del Paciente', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Por favor ingresa un nombre' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _especialidadController,
                decoration: const InputDecoration(labelText: 'Especialidad Médica', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Por favor ingresa la especialidad' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _fechaController,
                decoration: const InputDecoration(labelText: 'Fecha y Hora (ej. 15/10/2026 10:00 AM)', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Por favor ingresa la fecha' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _motivoController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Motivo de la Cita', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Por favor ingresa el motivo' : null,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _guardarCita,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(widget.id == null ? 'Guardar Cita' : 'Actualizar Cambios'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}