class Paquete {
  final int id;
  final String descripcion;
  final String direccionDestino;
  final double latitudDestino;
  final double longitudDestino;
  final String estado;

  Paquete({
    required this.id,
    required this.descripcion,
    required this.direccionDestino,
    required this.latitudDestino,
    required this.longitudDestino,
    required this.estado,
  });

  factory Paquete.fromJson(Map<String, dynamic> json) {
    return Paquete(
      id: json['id'],
      descripcion: json['descripcion'],
      direccionDestino: json['direccion_destino'],
      latitudDestino: json['latitud_destino'], // Ojo: en python es snake_case
      longitudDestino: json['longitud_destino'],
      estado: json['estado'],
    );
  }
}
