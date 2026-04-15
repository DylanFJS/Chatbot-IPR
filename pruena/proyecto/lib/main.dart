import 'package:flutter/material.dart';
void main(){
  runApp(const MiChatApp());
}
class MiChatApp extends StatelessWidget {
  const MiChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const PantallaChat(),
    );
  }
}
class PantallaChat extends StatefulWidget {
  const PantallaChat({super.key});

  @override
  State<PantallaChat> createState() => _PantallaChatState();
}

class _PantallaChatState extends State<PantallaChat> {
  List<String> mensajes = [];
  //Puente para leer el texto
  final controladorTexto = TextEditingController();
  void enviarMensaje(){
    String textoUsuario = controladorTexto.text;
    if (textoUsuario.isNotEmpty){
      setState(() {
        mensajes.add(textoUsuario);
      });
    }
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CED'),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.grey[200],
              child: Center(
                child: Text('Mensaje Guardado: ${mensajes.length}'),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controladorTexto, //conecta el teclado
                    decoration: InputDecoration(
                      hintText: "Escriba un mensaje",
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.0),
                        borderSide: BorderSide.none,
                      )

                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.green),
                  onPressed: enviarMensaje,
                )
              ],
            ),

          )
        ]
      ),
    );
    
  }
}

  
