import 'package:flutter/material.dart';
import '../models/paquete_model.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'detail_screen.dart'; // <--- IMPORTANTE: Asegúrate de tener este archivo
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Paquete>> _paquetesFuture;

  @override
  void initState() {
    super.initState();
    _cargarPaquetes();
  }

  void _cargarPaquetes() {
    setState(() {
      _paquetesFuture = _apiService.getPaquetes();
    });
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Borrar token
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mis Entregas'),
        actions: [
          IconButton(
            icon: Icon(Icons.exit_to_app),
            onPressed: _logout,
          )
        ],
      ),
      body: FutureBuilder<List<Paquete>>(
        future: _paquetesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No tienes paquetes asignados hoy."));
          }

          final paquetes = snapshot.data!;

          return ListView.builder(
            itemCount: paquetes.length,
            padding: EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final paquete = paquetes[index];
              return Card(
                elevation: 3,
                margin: EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading:
                      Icon(Icons.local_shipping, color: Colors.blue, size: 40),
                  title: Text(paquete.descripcion,
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 5),
                      Text("📍 ${paquete.direccionDestino}"),
                      SizedBox(height: 5),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                            color: paquete.estado == 'entregado'
                                ? Colors.green[100]
                                : Colors.orange[100],
                            borderRadius: BorderRadius.circular(5)),
                        child: Text(paquete.estado.toUpperCase(),
                            style: TextStyle(
                                fontSize: 10,
                                color: paquete.estado == 'entregado'
                                    ? Colors.green[900]
                                    : Colors.orange[900])),
                      )
                    ],
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),

                  // --- AQUÍ ESTABA EL ERROR, YA ESTÁ ARREGLADO ---
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailScreen(paquete: paquete),
                      ),
                    ).then((_) => _cargarPaquetes()); // Refrescar al volver
                  },
                  // -----------------------------------------------
                ),
              );
            },
          );
        },
      ),
    );
  }
}
