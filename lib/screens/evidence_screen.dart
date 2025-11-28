import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart'; // <--- NECESARIO PARA kIsWeb
import '../models/paquete_model.dart';
import '../services/api_service.dart';

class EvidenceScreen extends StatefulWidget {
  final Paquete paquete;

  EvidenceScreen({required this.paquete});

  @override
  _EvidenceScreenState createState() => _EvidenceScreenState();
}

class _EvidenceScreenState extends State<EvidenceScreen> {
  File? _imageFile;
  final _picker = ImagePicker();
  bool _isSending = false;

  // Variables para guardar la imagen en web (XFile)
  XFile? _webImage;

  // 1. TOMAR FOTO (Compatible con Web y Móvil)
  Future<void> _tomarFoto() async {
    final pickedFile =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);

    if (pickedFile != null) {
      setState(() {
        // Guardamos la referencia original para Web
        _webImage = pickedFile;
        // Guardamos como File para Móvil
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // 2. ENVIAR DATOS (GPS + FOTO)
  Future<void> _finalizarEntrega() async {
    if (_webImage == null && _imageFile == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Debes tomar una foto')));
      return;
    }

    setState(() => _isSending = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      // Convertir imagen a Base64 (Compatible Web/Móvil)
      List<int> imageBytes;
      if (kIsWeb) {
        imageBytes = await _webImage!.readAsBytes();
      } else {
        imageBytes = await _imageFile!.readAsBytes();
      }

      String base64Image = base64Encode(imageBytes);

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final url = Uri.parse(
          '${ApiService.baseUrl}/paquetes/${widget.paquete.id}/entregar');

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'foto_base64': base64Image,
          'latitud_actual': position.latitude,
          'longitud_actual': position.longitude,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('¡Entrega Exitosa!')));
        Navigator.pop(context);
        Navigator.pop(context);
      } else {
        throw Exception('Error en servidor: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Capturar Evidencia')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Paquete #${widget.paquete.id}",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),

            // --- VISTA PREVIA CORREGIDA PARA WEB ---
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.grey[200],
              child: (_imageFile == null && _webImage == null)
                  ? Icon(Icons.camera_alt, size: 50, color: Colors.grey)
                  : kIsWeb
                      ? Image.network(_webImage!.path,
                          fit: BoxFit.cover) // PARA CHROME
                      : Image.file(_imageFile!,
                          fit: BoxFit.cover), // PARA CELULAR
            ),
            // ----------------------------------------

            SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _tomarFoto,
              icon: Icon(Icons.camera),
              label: Text("ABRIR CÁMARA / SUBIR FOTO"),
            ),

            SizedBox(height: 40),

            if (_imageFile != null || _webImage != null)
              _isSending
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _finalizarEntrega,
                      child: Text("FINALIZAR ENTREGA (GPS + FOTO)"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 50),
                      ),
                    )
          ],
        ),
      ),
    );
  }
}
