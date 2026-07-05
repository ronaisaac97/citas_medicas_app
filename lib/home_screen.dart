import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cita_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Función automática para borrar la cita de Firebase
  void _eliminarCita(BuildContext context, String id) async {
    try {
      await FirebaseFirestore.instance.collection('citas').doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Cita eliminada correctamente!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Citas Médicas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Lee la base de datos en tiempo real
        stream: FirebaseFirestore.instance.collection('citas').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay citas registradas.', style: TextStyle(fontSize: 16)),
            );
          }

          final citas = snapshot.data!.docs;

          return ListView.builder(
            itemCount: citas.length,
            itemBuilder: (context, index) {
              final doc = citas[index];
              final cita = doc.data() as Map<String, dynamic>;
              final id = doc.id; // El ID único de la cita en Firebase

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 3,
                child: ListTile(
                  title: Text(
                    cita['paciente'] ?? 'Sin Nombre',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    'Especialidad: ${cita['especialidad']}\nFecha: ${cita['fecha']}\nMotivo: ${cita['motivo']}',
                    style: const TextStyle(height: 1.3),
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // BOTÓN MODIFICAR (Icono de lápiz naranja)
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () {
                          // Abre la pantalla de formulario mandándole los datos para editar
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CitaScreen(cita: cita, id: id),
                            ),
                          );
                        },
                      ),
                      // BOTÓN ELIMINAR (Icono de basura roja)
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          // Al darle clic, borra la cita de inmediato
                          _eliminarCita(context, id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      // Botón flotante "+" abajo a la derecha para crear nuevas citas
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CitaScreen()),
          );
        },
      ),
    );
  }
}