const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');

const app = express();
app.use(cors()); 
app.use(express.json());

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',      
  password: 'Uis26.',     
  database: 'chatbot_db'
});

// 2. Tocamos la puerta para ver si nos deja entrar
db.connect((err) => {
  if (err) {
    console.error('🚨 Error conectando a MySQL. Revisa tu contraseña o si el servicio está encendido:', err);
    return;
  }
  console.log('✅ ¡Conexión exitosa a la base de datos MySQL! 🚀');
});

// 3. Creamos la ruta de entrega (Lo que Flutter va a consultar)
app.get('/api/horarios', (req, res) => {
  const query = `
    SELECT u.nombre, h.dia_semana, h.hora_inicio, h.hora_fin, h.asignatura 
    FROM usuarios u 
    JOIN horarios h ON u.id_usuario = h.id_usuario
  `;

  app.get('/api/preguntas', (req, res) => {
  const sql = "SELECT * FROM preguntas"; 

  db.query(sql, (err, results) => {
    if (err) {
      console.error("❌ Error al traer las preguntas:", err);
      return res.status(500).json({ error: "Error en el servidor" });
    }
    console.log(`✅ Se enviaron ${results.length} preguntas a Flutter.`);
    res.json(results);
  });
});

  
  db.query(query, (err, results) => {
    if (err) {
      res.status(500).send('Error consultando la base de datos');
      return;
    }
    res.json(results); // Enviamos los datos limpios
  });
});

// 4. Encendemos el servidor en el puerto 3000
app.listen(3000, () => {
  console.log('🌐 Servidor listo y escuchando en http://localhost:3000');
});


app.post('/api/usuario', (req, res) => {
  const { codigo, password } = req.body; 

  // PASO 1: Buscamos SOLO por el código para ver si el usuario existe
  const sql = "SELECT * FROM usuarios WHERE codigo = ?";
  
  db.query(sql, [codigo], (err, results) => {
    if (err) {
      console.error("Error en login:", err);
      return res.status(500).json({ error: "Error del servidor" });
    }

    // Si la lista de resultados está vacía, el usuario no está en la base de datos
    if (results.length === 0) {
      return res.json({ 
        exito: false, 
        mensaje: "El usuario no existe" 
      });
    }

    // PASO 2: El usuario sí existe. Guardamos sus datos y revisamos la clave
    const usuarioEncontrado = results[0];

    if (usuarioEncontrado.pass === password) {
      // Todo coincide perfectamente
      console.log("📦 Datos sacados de MySQL:", usuarioEncontrado);
      res.json({ 
        exito: true, 
        usuario: usuarioEncontrado 
      });
    } else {
      // El usuario existe, pero escribió mal la contraseña
      res.json({ 
        exito: false, 
        mensaje: "Contraseña incorrecta" 
      });
    }
  });
});