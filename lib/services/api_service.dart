import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart'; // NECESARIO PARA kIsWeb
import '../models/paquete_model.dart';

class ApiService {
  // Configuración automática de IP
  // Si es Web (Chrome) usa localhost, si es Android usa 10.0.2.2
  static String baseUrl =
      kIsWeb ? 'http://127.0.0.1:8000' : 'http://10.0.2.2:8000';

  // --- LOGIN ---
  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/token'),
        body: {'username': username, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final token = data['access_token'];

        // Guardar token en memoria del cel
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        return true;
      } else {
        print("Error Login: ${response.body}"); // Para depuración
        return false;
      }
    } catch (e) {
      print("Error de conexión: $e");
      return false;
    }
  }

  // --- OBTENER PAQUETES ---
  Future<List<Paquete>> getPaquetes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.get(
      Uri.parse('$baseUrl/mis-paquetes'),
      headers: {
        'Authorization': 'Bearer $token', // Enviamos el token
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> body = json.decode(response.body);
      List<Paquete> paquetes =
          body.map((dynamic item) => Paquete.fromJson(item)).toList();
      return paquetes;
    } else {
      throw Exception('Error al cargar paquetes: ${response.statusCode}');
    }
  }
}
