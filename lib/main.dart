import 'package:flutter/material.dart';
import 'memorama.dart'; // Importar nuestro juego de memorama

// PUNTO DE ENTRADA DE LA APLICACIÓN
// Esta función se ejecuta cuando se inicia la app
void main() {
  runApp(const MemoryGameApp()); // Inicializar la aplicación
}

class MemoryGameApp extends StatelessWidget {
  const MemoryGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // CONFIGURACIÓN BÁSICA DE LA APP
      title: 'Memorama 4x4',              // Título de la aplicación
      
      // TEMA Y COLORES DE LA APLICACIÓN
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), 
        useMaterial3: true,              
      ),
      
      // PANTALLA INICIAL
      home: const MemoryGameScreen(),     // Ir directamente al juego
      
      // CONFIGURACIONES ADICIONALES
      debugShowCheckedModeBanner: false,  // Ocultar banner de "Debug" en la esquina
    );
  }
}
