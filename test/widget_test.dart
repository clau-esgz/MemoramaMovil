// Prueba básica para el juego de Memorama
// Verifica que la aplicación se inicie correctamente

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:memorama_app/main.dart';

void main() {
  testWidgets('Memorama app smoke test', (WidgetTester tester) async {
    // Construir nuestra app de memorama
    await tester.pumpWidget(const MemoryGameApp());

    // Verificar que el título aparezca
    expect(find.text('Memorama 4x4'), findsOneWidget);
    
    // Verificar que el contador de pares esté en 0
    expect(find.text('Pares encontrados: 0/8'), findsOneWidget);
    
    // Verificar que el botón de reiniciar exista
    expect(find.text('Reiniciar'), findsOneWidget);
    
    // Verificar que haya 16 cartas (cuadrícula 4x4)
    expect(find.byIcon(Icons.help_outline), findsNWidgets(16));
  });
}
