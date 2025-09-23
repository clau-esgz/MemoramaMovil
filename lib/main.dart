import 'package:flutter/material.dart';
import 'package:memorama_app/constantes.dart';
import 'menu.dart';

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
      title: 'Memorama',
      
      // TEMA Y COLORES DE LA APLICACIÓN
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: azulMarino), 
        useMaterial3: true,              
      ),
      
  // PANTALLA INICIAL
  home: const MenuScreen(),     
      
      // CONFIGURACIONES ADICIONALES
      debugShowCheckedModeBanner: false,// Ocultar banner de "Debug" en la esquina
    );
  }
}
