import 'package:flutter/material.dart';
import 'constantes.dart';
import 'dart:math';


//carta
class GameCard {
  final int id;
  final Color color;
  bool isFlipped;
  bool isMatched;

  GameCard({
    required this.id,
    required this.color,
    this.isFlipped = false,
    this.isMatched = false,
  });
}
//esto es un widget de carta con animación simple funciona de la siguiente manera: 
//cuando la carta está boca abajo, muestra la carta con la imagen de la uaslp
class MemoryCard extends StatelessWidget {
  final GameCard card; //carta que representa
  final VoidCallback onTap;//acción al tocar la carta
  final bool isSelected;//variable bool que nos indica si la carta está seleccionada 
  final bool isMismatch; //si está en estado de error temporal
  final bool isMatchHighlight; //si está resaltada por match reciente

  const MemoryCard({ //constructor que indica que los parámetros son obligatorios y esto nos servira para validar que no se pueda tocar una carta ya volteada o emparejada
    super.key,//llama al constructor padre
    required this.card,
    required this.onTap,
    required this.isSelected,
    required this.isMismatch,
    required this.isMatchHighlight,
  });

  @override
  Widget build(BuildContext context) { //construye el widget, un widget es un componente visual en Flutter
    final double targetAngle = (card.isFlipped || card.isMatched) ? 3.14159 : 0.0; //esto lo que hace es definir el ángulo de rotación de la carta, si la carta está volteada o emparejada, el ángulo es pi (180 grados), de lo contrario es 0 (frente)

    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: targetAngle),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        builder: (context, angle, child) {
          final bool showFront = angle <= 3.14159 / 2;

          return SizedBox( //tamaño de caja
            width: 110,
            height: 110,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) //perspectiva para 3D
                ..rotateY(angle),
              child: Stack(
                children: [
                  //frente foto facultad
                  if (showFront)
                    _buildFace(
                      background: Colors.grey[300]!,
                      borderColor: isMismatch
                          ? Colors.red
                          : (isMatchHighlight
                              ? Colors.green
                              : (isSelected ? azulMarino : blanco)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/BackCard.png',//imagen facultad
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => const Icon(
                            Icons.help_outline,
                            size: 30,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),

                  //reverso se rota 180° para evitar espejo
                  if (!showFront)
                    Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(3.14159),
                      child: _buildFace(
                        background: card.color,
                        borderColor: isMismatch
                            ? Colors.red
                            : (isMatchHighlight
                                ? Colors.green
                                : (isSelected ? azulMarino : blanco)), //borde según estado
                        child: const Icon(Icons.favorite, size: 30, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFace({required Color background, required Color borderColor, required Widget child}) {
    return Container(
      //tamaño carta
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}

//PANTALLA PRINCIPAL
class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  List<GameCard> cards = [];
  List<int> selectedCards = [];
  Set<int> mismatchCards = {}; //temporalmente marcados en rojo
  Set<int> matchHighlightCards = {}; //temporalmente marcados en verde
  bool canSelect = false;
  int pairsFound = 0;
  bool gameWon = false;
  bool showingPreview = false;
//esto es provisional pues despues de añadiran imagenes
  final List<Color> gameColors = [
    Colors.red, Colors.blue, Colors.green, Colors.yellow,
    Colors.purple, Colors.orange, Colors.pink, Colors.teal,
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    cards.clear();
    selectedCards.clear();
    mismatchCards.clear();
    matchHighlightCards.clear();
    pairsFound = 0;
    gameWon = false;
    canSelect = false;
    showingPreview = true;

    //creamos 16 cartas (8 pares)
    for (int i = 0; i < 8; i++) {
      cards.add(GameCard(id: i * 2, color: gameColors[i]));
      cards.add(GameCard(id: i * 2 + 1, color: gameColors[i]));
    }
     //mezclar cartas
    cards.shuffle(Random());

    //mostramos las cartas por unos segundos para que el usuario memorice y luego juegue
    for (var card in cards) {
      card.isFlipped = true;
    }
    setState(() {});

      //después de 3 segundos, ocultar y empezar juego
      Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        for (var card in cards) {
          card.isFlipped = false;
        }
        canSelect = true;
        showingPreview = false;
        setState(() {});
      }
    });
  }
//ahora esto es para manejar la lógica de cuando se toca una carta
  void _onCardTapped(int index) { //si una carta ya está volteada, emparejada o seleccionada, no hacer nada
    if (!canSelect || cards[index].isFlipped || cards[index].isMatched || selectedCards.contains(index)) {
      return;
    }
//si no, volteamos la carta y la añadimos a la lista de seleccionadas
    setState(() {
      cards[index].isFlipped = true;
      selectedCards.add(index);
    });
//si ya hay dos cartas seleccionadas, verificamos si hacen par
    if (selectedCards.length == 2) {
      _checkMatch();
    }
  }
//checamos si las dos cartas seleccionadas hacen par
  void _checkMatch() {
    canSelect = false;
    final firstCard = cards[selectedCards[0]];
    final secondCard = cards[selectedCards[1]];
//por ahora se hace con el color, pero después se hará con imagenes
    if (firstCard.color == secondCard.color) {
      setState(() {
        firstCard.isMatched = true;
        secondCard.isMatched = true;
        pairsFound++;
        matchHighlightCards = {selectedCards[0], selectedCards[1]};
      });
      // mantener borde verde por ~1s
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            matchHighlightCards.clear();
          });
        }
      });
      selectedCards.clear();
      canSelect = true;

      if (pairsFound == 8) {
        setState(() {
          gameWon = true;
        });
        _showWinDialog();
      }
    } else {
      // Marcar en rojo un instante antes de voltear de regreso
      setState(() {
        mismatchCards = {selectedCards[0], selectedCards[1]};
      });

      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            firstCard.isFlipped = false;
            secondCard.isFlipped = false;
            mismatchCards.clear();
          });
          selectedCards.clear();
          canSelect = true;
        }
      });
    }
  }
//mensajes de victoria
  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('¡Felicitaciones!'),
          content: const Text('🎉 ¡Has ganado el juego! 🎉'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _initializeGame();
              },
              child: const Text('Jugar de nuevo'),
            ),
          ],
        );
      },
    );
  }
//Todo esto es para construir la interfaz de usuario, en donde se muestra el estado del juego, la cuadrícula de cartas y el botón de reinicio
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Memorama 4x4'),
        backgroundColor: azulMarino,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //mensaje de estado
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: showingPreview
                  ? const Text(
                      '👀 ¡Memoriza las posiciones! 👀',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Pares: $pairsFound/8',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 20),
                        ElevatedButton(
                          onPressed: _initializeGame,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: amarillo,
                            foregroundColor: Colors.black,
                          ),
                          child: const Text('Reiniciar'),
                        ),
                      ],
                    ),
            ),
            // Cuadrícula del juego
            Container(
              width: 520,
              height: 520,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: azulClaro.withOpacity(0.1),
                    spreadRadius: 5,
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [ //aqui se crean las filas de cartas y se llaman a la función que crea las filas
                  _buildRow([0, 1, 2, 3]),
                  _buildRow([4, 5, 6, 7]),
                  _buildRow([8, 9, 10, 11]),
                  _buildRow([12, 13, 14, 15]),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
//construimos una fila de cartas
  Widget _buildRow(List<int> indices) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: indices.map((index) {
        return MemoryCard(
          card: cards[index],
          onTap: () => _onCardTapped(index),
          isSelected: selectedCards.contains(index),
          isMismatch: mismatchCards.contains(index),
          isMatchHighlight: matchHighlightCards.contains(index),
        );
      }).toList(),
    );
  }
}