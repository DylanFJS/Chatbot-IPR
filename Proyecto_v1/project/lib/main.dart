import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'login_screen.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IPRED',
      // Quité 'initialRoute' porque en Flutter si usas 'home' no es necesario
      // y a veces causa conflictos si no declaras un mapa de rutas.
      home: const PantallaLogin(), 
    );
  }
}

class Inicio extends StatefulWidget {
  // 1. Recibimos los datos del usuario logueado
  final Map<String, dynamic> usuarioLogueado; 

  const Inicio({super.key, required this.usuarioLogueado});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  List<Map<String, String>> mensajes = [];
  List<dynamic> baseDeDatos = [];
  List<dynamic> tablaPreguntas = [];
  final controladorTexto = TextEditingController();

  // Llave de acceso
  final String apiKey = 'AIzaSyCBsl07GGUjg5TNd3TdjK4IYLR5MN9t-qw';
  
  late GenerativeModel model; 

  @override
  void initState() {
    super.initState();
    obtenerHorariosDesdeMySQL();
    obtenerPreguntasDesdeMySQL();
    print("🕵️‍♂️ DATOS DEL USUARIO LOGUEADO: ${widget.usuarioLogueado}");

    String nombreUsuario = widget.usuarioLogueado['nombre'] ?? 'Estudiante';

    // Agregamos el primer mensaje personalizado de CED
    mensajes.add({
      "remitente": "bot",
      "texto": "¡Hola, $nombreUsuario! Soy CED, tu asistente virtual. ¿En qué te puedo ayudar hoy respecto al IPRED?"
    });

    model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: apiKey,
      systemInstruction: Content.system("""Eres CED, un asistente virtual amigable, empático y experto. Responde siempre de forma clara, natural y como si fueras una persona real ayudando a un amigo. Nunca suenes como un robot.
      Sé conciso y directo en tus respuestas.
      Solo usa informacion obtenida, cualquier otra pregunta fuera de tus funciones no son validas y se indican al usuario.
      En la base de datos se encuentra el codigo del usuario, y ese codigo tambien se encuentra en los horarios, tenlo en cuenta al revisar la informacion.
      A veces los nombres tienen tildes, pero como tal pueden preguntar sin tilde, entonces verifica que el nombre sea igual, como si no tuvieran tilde en la base de datos, y asocialos con el codigo que se encuentra en horarios y usuarios.
      Si te piden el horario sin especificar dias u horas, dales todos los dias y las horas que tengan clase.
      Nunca digas que solo puedes ver el horario general. Tú tienes el poder de ver de quién es cada clase leyendo la propiedad "nombre".
      En caso de que pregunten por el horario, sin especificar, mostraras los dias que tienen clase, la hora de inicio y de fin, y que materias ven en ese intervalo de tiempo.
      Al preguntar por el horario, debes buscar que id_usuario esta conectado a los dias que tienen clase en horarios y mostrar todos los dias que tiene clase, y revisar en usuarios a que id_usuario esta conetado el nombre.
      Si te preguntan la base de datos, o datos internos, di que no puedes dar esa informacion.
      Las preguntas pueden ser personalizadas, pero intenta asociar lo que preguntan a lo que se encuentra en la tabla "preguntas".
      Teniendo en cuenta que esto es el sistema de usuarios, los estudiantes solo pueden preguntar por su propia informacion, no tienen permitido otras funciones o saber la informacion de otra persona.
      Si te piden el horario, dales dias y horas que tiene clase, si te piden saber que dias tienen clase, solo indicale los dias, no le desde las horas si no te lo piden directamente, si te preguntan las horas que tienen clase sin especificar antes o en el momento que dias quieren, entonces preguntales el dia que quieren saber el horario."""),
    );
  }

  Future<void> obtenerHorariosDesdeMySQL() async {
    final String urlApi = 'http://10.0.2.2:3000/api/horarios';

    try {
      print('⏳ Buscando horarios en tu servidor Node.js...');
      final respuesta = await http.get(Uri.parse(urlApi));

      if (respuesta.statusCode == 200) {
        setState(() { 
          baseDeDatos = json.decode(utf8.decode(respuesta.bodyBytes));
        });
        print('✅ ¡Conexión exitosa a MySQL desde Flutter!');
        print('📚 Se descargaron ${baseDeDatos.length} clases.');
      } else {
        print('❌ Error del servidor: ${respuesta.statusCode}');
      }
    } catch (e) {
      print('🚨 Error de red: No se pudo conectar. Detalle: $e');
    }
  }

  Future<void> obtenerPreguntasDesdeMySQL() async {
    final String urlApi = 'http://10.0.2.2:3000/api/preguntas'; 
    try {
      final respuesta = await http.get(Uri.parse(urlApi));
      if (respuesta.statusCode == 200) {
        setState(() { 
          tablaPreguntas = json.decode(utf8.decode(respuesta.bodyBytes));
        });
        print('✅ Preguntas descargadas: ${tablaPreguntas.length}');
      }
    } catch (e) {
      print('🚨 Error al traer preguntas: $e');
    }
  }

  void enviarMensaje() async {
    final textoUsuario = controladorTexto.text; 
    if (textoUsuario.isEmpty) return;

    setState(() {
      mensajes.add({
        "remitente": "yo",
        "texto": textoUsuario
      });
      controladorTexto.clear(); 
    });

    try {
      String prompt = "";
      String textoMinusculas = textoUsuario.toLowerCase();

      // 🕵️‍♂️ EL TRUCO MAESTRO: Extraemos datos y armamos la instrucción secreta
      String nombreActual = widget.usuarioLogueado['nombre'] ?? 'Estudiante';
      String codigoActual = widget.usuarioLogueado['codigo']?.toString() ?? 'Desconocido';
      
      String contextoInvisible = "Instrucción interna: Estás hablando con el estudiante $nombreActual, cuyo código es $codigoActual. "
                                 "Usa este código para filtrar sus horarios si te los pide. "
                                 "Responde amablemente a su siguiente solicitud: ";

      // FILTRO INTELIGENTE
      if (textoMinusculas.contains('horario') || 
          textoMinusculas.contains('clase') || 
          textoMinusculas.contains('materia') || 
          textoMinusculas.contains('hora') || 
          textoMinusculas.contains('día') || 
          textoMinusculas.contains('dia') ||
          textoMinusculas.contains('código') ||
          textoMinusculas.contains('codigo') ||
          textoMinusculas.contains('profesor') ||
          textoMinusculas.contains('numero') ||
          textoMinusculas.contains('contacto'))  
          {
        
        // SÍ: Comprimimos la base de datos y la adjuntamos
        String datosParaIA = baseDeDatos.map((fila) {
          if (fila is Map) {
            return fila.values.join('|'); 
          }
          return '';
        }).join('\n');

        String datosPreguntas = tablaPreguntas.map((f) => f is Map ? f.values.join('|') : '').join('\n');

        prompt = """
        $contextoInvisible

        Base de datos:
        $datosParaIA

        Tabla de preguntas:
        $datosPreguntas

        Pregunta usuario:
        $textoUsuario
        """;
        print("Enviando con Base de Datos (Pesado)"); 
      } else {
        // En texto simple también inyectamos el contexto por si pregunta algo como "¿quién soy?"
        prompt = "$contextoInvisible $textoUsuario";
        print("⚡ Enviando texto simple (Rápido)");
      }

      // Enviamos el mensaje a Gemini
      final respuestaIA = await model.generateContent([Content.text(prompt)]);

      if (mounted) {
        setState(() {
          mensajes.add({
            "remitente": "bot",
            "texto": respuestaIA.text ?? "Me quedé sin palabras."
          });
        });
      }
      
    } catch (e) {
      print ("El error es $e");
      if (mounted) {
        setState(() {
          mensajes.add({
            "remitente": "bot",
            "texto": "Uy, los servidores de Google están muy ocupados en este momento (Error 503). Dame un minuto y volvemos a intentar."
          });
        });
      }
    }
  }

  // DISEÑO VISUAL 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CED'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.grey[300],
              child: ListView.builder(
                itemCount: mensajes.length,
                itemBuilder: (context, index) {
                  final mensaje = mensajes[index];
                  final esMio = mensaje["remitente"] == "yo";

                  return Align(
                    alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 10.0),
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: esMio ? Colors.green[100] : Colors.white,
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: Text(
                        mensaje["texto"]!,
                        style: const TextStyle(fontSize: 16.0),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controladorTexto,
                    decoration: InputDecoration(
                      hintText: 'Mensaje',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.amber),
                    onPressed: enviarMensaje, 
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}