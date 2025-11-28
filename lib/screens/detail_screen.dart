import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/paquete_model.dart';
import 'evidence_screen.dart'; // La crearemos en el siguiente paso

class DetailScreen extends StatelessWidget {
  final Paquete paquete;

  DetailScreen({required this.paquete});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detalle del Paquete')),
      body: Column(
        children: [
          // 1. EL MAPA (Ocupa la mitad de la pantalla)
          Expanded(
            flex: 2, // 2/3 de la pantalla
            child: FlutterMap(
              options: MapOptions(
                initialCenter:
                    LatLng(paquete.latitudDestino, paquete.longitudDestino),
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.paquexpress.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(
                          paquete.latitudDestino, paquete.longitudDestino),
                      width: 80,
                      height: 80,
                      child:
                          Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. LA INFORMACIÓN (Abajo)
          Expanded(
            flex: 1,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Dirección de Entrega:",
                      style: TextStyle(color: Colors.grey)),
                  Text(paquete.direccionDestino,
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text("Descripción:", style: TextStyle(color: Colors.grey)),
                  Text(paquete.descripcion, style: TextStyle(fontSize: 16)),
                  Spacer(),

                  // BOTÓN PARA IR A TOMAR FOTO
                  paquete.estado == 'pendiente'
                      ? ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EvidenceScreen(paquete: paquete),
                              ),
                            );
                          },
                          icon: Icon(Icons.camera_alt),
                          label: Text("CAPTURAR EVIDENCIA"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[800],
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 15),
                          ),
                        )
                      : Container(
                          padding: EdgeInsets.all(15),
                          color: Colors.green[100],
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 10),
                              Text("PAQUETE ENTREGADO",
                                  style: TextStyle(
                                      color: Colors.green[800],
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
