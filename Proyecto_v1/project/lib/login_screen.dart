import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project/main.dart'; // Revisa que esta ruta apunte bien a tu archivo de Inicio

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final controlCodigo = TextEditingController();
  final controlPassword = TextEditingController();
  bool cargando = false;

  Future<void> intentarLogin() async {
    setState(() { cargando = true; });
    final String urlApi = 'http://10.0.2.2:3000/api/usuario';

    try {
      final respuesta = await http.post(
        Uri.parse(urlApi),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "codigo": controlCodigo.text,
          "password": controlPassword.text
        }),
      );

      // Verificamos si la ruta existe y Node responde bien (200)
      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(respuesta.body);

        if (datos['exito'] == true) {
          // ¡Login exitoso! Navegamos al Chat
          print("📥 Datos que llegaron al Login: ${datos['usuario']}");
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Inicio(usuarioLogueado: datos['usuario'],)), 
            );
          }
        } else {
          // Mostramos error de usuario o contraseña en pantalla (Cartel rojo)
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(datos['mensaje'] ?? 'Error desconocido'), 
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      } else {
        // Error de servidor (ej: 404 Ruta no encontrada, o 500 error en Node)
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error del servidor: ${respuesta.statusCode}'), 
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      print("🚨 Error de red capturado: $e");
      // Si Node.js está apagado o no hay internet, te avisa en pantalla
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo conectar con el servidor (Revisa Node.js)'), 
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      setState(() { cargando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, size: 100, color: Colors.green),
            const SizedBox(height: 20),
            const Text("Bienvenido a CED", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            TextField(
              controller: controlCodigo,
              decoration: const InputDecoration(labelText: 'Código de Usuario', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: controlPassword,
              obscureText: true, // Oculta la contraseña
              decoration: const InputDecoration(labelText: 'Contraseña', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            cargando 
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 50)),
                  onPressed: intentarLogin,
                  child: const Text('Ingresar', style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
          ],
        ),
      ),
    );
  }
}