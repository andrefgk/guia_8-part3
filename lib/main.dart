import 'package:flutter/material.dart'; // Importa el paquete de Flutter para construir interfaces gráficas.
import 'package:flutter_sqlite/database_helper.dart'; // Importa el archivo que contiene la lógica de acceso a la base de datos SQLite.
import 'libros.dart'; // Importa el modelo de datos 'Libro'.

void main() {
  runApp(const MyApp()); // Función principal que inicia la aplicación ejecutando el widget MyApp.
}

class MyApp extends StatelessWidget { // Define el widget principal de la aplicación como StatelessWidget.
  const MyApp ({super.key}); // Constructor constante con clave opcional.

  @override
  Widget build (BuildContext context) { // Método que construye la interfaz del widget.
    return MaterialApp( // Retorna una aplicación Material.
      title: 'Flutter Demo', // Título de la aplicación.
      theme: ThemeData( // Define el tema visual de la app.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), // Genera una paleta de colores basada en un color semilla.
        useMaterial3: true, // Activa el uso de Material Design 3.
      ),
      home: const MyHomePage(), // Define la pantalla principal como MyHomePage.
    );
  }
}

class MyHomePage extends StatefulWidget { // Define un widget con estado para manejar cambios dinámicos.
  const MyHomePage({super.key}); // Constructor constante con clave opcional.

  @override
  State<MyHomePage> createState() => _MyHomePageState (); // Crea el estado asociado al widget.
}

class _MyHomePageState extends State<MyHomePage> { // Clase que contiene el estado de MyHomePage.
  final DatabaseHelper _dbHelper =DatabaseHelper (); // Instancia del helper para manejar la base de datos.
  final TextEditingController _EditTituloLibro = TextEditingController(); // Controlador para el campo de texto del título del libro.
  List<Libro> _items = []; // Lista que almacenará los libros recuperados de la base de datos.

  @override
  void initState() { // Método que se ejecuta al iniciar el estado del widget.
    super.initState (); // Llama al método initState de la clase padre.
    _cargarListaLibros (); // Carga la lista de libros desde la base de datos.
  }

  Future<void> _cargarListaLibros() async { // Método asincrónico para cargar libros desde la base de datos.
    final items = await _dbHelper.getItems (); // Obtiene los libros usando el helper.
    setState(() {
      _items = items; // Actualiza el estado con la lista de libros.
    });
  }

  void _agregarNuevoLibro(String tituloLibro) async { // Método para agregar un nuevo libro.
    final nuevoLibro = Libro(tituloLibro: tituloLibro); // Crea una instancia de Libro con el título ingresado.
    await _dbHelper.insertLibro(nuevoLibro); // Inserta el libro en la base de datos.
    print("SE AGREGO EL NUEVO LIBRO"); // Imprime mensaje en consola.
    _EditTituloLibro.clear(); // ✅ Limpia el campo de texto después de agregar.
    _cargarListaLibros(); // Recarga la lista de libros.
  }

  void _eliminarLibro(int id) async { // Método para eliminar un libro por su ID.
    await _dbHelper.eliminar('libros', where: 'id = ?', whereArgs: [id]); // Elimina el libro usando condiciones.
    _cargarListaLibros(); // Recarga la lista de libros.
  }

  void _mostrarMensajeModificar (int id) { // Muestra un diálogo de confirmación para eliminar un libro.
    showDialog(
      context: context, // Contexto actual del widget.
      builder: (context) {
        return AlertDialog( // Crea un cuadro de diálogo.
          title: Text("Confirmar eliminacion"), // Título del diálogo.
          content: Text("Estas seguro de que quieres eliminar este libro?"), // Mensaje de confirmación.
          actions: [ // Botones de acción.
            TextButton(
              onPressed: () {
                _eliminarLibro(id); // Elimina el libro.
                Navigator.of(context).pop(); // Cierra el diálogo.
              },
              child: Text("Cancelar"), // Texto del botón.
            ),
            TextButton(
              onPressed: () {
                _eliminarLibro(id); // Elimina el libro.
                Navigator.of(context).pop(); // Cierra el diálogo.
              },
              child: Text("Eliminar"), // Texto del botón.
            ),
          ],
        );
      },
    );
  }

  void _actualizarLibro (int id, String nuevoTitulo) async { // Método para actualizar el título de un libro.
    await _dbHelper.actualizar( // Llama al método actualizar del helper.
      'libros', // Tabla a modificar.
      {'tituloLibro': nuevoTitulo}, // Nuevo valor.
      where: 'id = ?', // Condición.
      whereArgs: [id], // Argumento de la condición.
    );
    _cargarListaLibros(); // Recarga la lista de libros.
  }

  void _ventanaEditar (int id, String tituloActual) { // Muestra un diálogo para editar el título del libro.
    TextEditingController _tituloController = TextEditingController(text: tituloActual); // Controlador con el título actual.
    showDialog(
      context: context, // Contexto actual.
      builder: (context) {
        return AlertDialog( // Cuadro de diálogo.
          title: Text("Modificar Titulo del Libro"), // Título del diálogo.
          content: TextField( // Campo de texto para ingresar el nuevo título.
            controller: _tituloController, // Controlador del campo.
            decoration: InputDecoration(
              hintText: "Escribe el nuevo titulo", // Texto de ayuda.
            ),
          ),
          actions: [ // Botones de acción.
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cierra el diálogo.
              },
              child: Text("Cancelar"), // Texto del botón.
            ),
            TextButton(
              onPressed: () {
                if (_tituloController.text!.isNotEmpty){ // Verifica que el campo no esté vacío.
                  _actualizarLibro(id, _tituloController.text.toString()); // Actualiza el libro.
                }
                Navigator.of(context).pop(); // Cierra el diálogo.
              },
              child: Text("Guardar"), // Texto del botón.
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) { // Método que construye la interfaz principal.
    return Scaffold( // Estructura básica de la pantalla.
      appBar: AppBar( // Barra superior.
        title: Text("SqLite Flutter"), // Título de la barra.
        backgroundColor: Theme.of(context).colorScheme.primaryContainer, // Color de fondo.
      ),
      body: Column( // Cuerpo de la pantalla en forma de columna.
        children: [
          //  FORMULARIO INTEGRADO (Actividad 3)
          Padding(
            padding: const EdgeInsets.all(8.0), // Espaciado alrededor del formulario.
            child: Row( // Fila que contiene el campo de texto y el botón.
              children: [
                Expanded(
                  child: TextField( // Campo de texto para ingresar el título del libro.
                    controller: _EditTituloLibro, // Controlador del campo.
                    decoration: InputDecoration(
                      hintText: "Ingrese el título del libro", // Texto de ayuda.
                    ),
                  ),
                ),
                SizedBox(width: 8), // Espacio entre el campo y el botón.
                IconButton(
                  icon: Icon(Icons.add, color: Colors.blue), // Ícono del botón de agregar.
                  onPressed: () {
                    if (_EditTituloLibro.text.isNotEmpty) { // Verifica que el campo no esté vacío.
                      _agregarNuevoLibro(_EditTituloLibro.text.toString()); // Agrega el nuevo libro.
                      // ✅ EL CAMPO SE LIMPIA AUTOMÁTICAMENTE DESPUÉS DE AGREGAR
                      _EditTituloLibro.clear(); // Esta línea es clave para limpiar el campo.
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated( // Lista de libros con separadores.
              itemCount: _items.length, // Número de elementos en la lista.
              separatorBuilder: (context, index) => Divider(), // Separador entre elementos.
              itemBuilder: (context, index) {
                final libro = _items[index]; // Obtiene el libro actual.
                return ListTile( // Elemento de la lista.
                  title: Text(libro.tituloLibro), // Muestra el título del libro.
                  subtitle: Text('ID: ${libro.id}'), // Muestra el ID del libro.
                  trailing: IconButton( // Botón para eliminar el libro.
                    icon: Icon(Icons.delete, color: Colors.grey), // Ícono de eliminar.
                    onPressed: () {
                      _mostrarMensajeModificar(libro.id!); // Muestra el diálogo de confirmación.
                    },
                  ),
                  onTap: () {
                    _ventanaEditar(libro.id!, libro.tituloLibro); // Abre el diálogo para editar el libro.
                  },
                );
              },
            ),
          ),
        ],
      ),
      // Se elimina el FloatingActionButton
    );
  }
}