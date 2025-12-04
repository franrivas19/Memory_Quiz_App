import 'dart:async';
import 'dart:math';
import 'items_list.dart'; // Asegúrate de tener este archivo con la lista de items
import 'package:flutter/material.dart';

void main() {
  runApp(const MemoryGameApp());
}

class MemoryGameApp extends StatelessWidget {
  const MemoryGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Juego de Memoria',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MemoryGameScreen(),
    );
  }
}

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  Timer? _delayTimer;
  late int randomIndex = Random().nextInt(5); // 0 a 4
  late List<int> tams = [4, 5, 6, 7, 8, 9];
  late int tam = tams[randomIndex];
  // Tamaño del grid, busccando que sea cuadrado o casi cuadrado
  late int filas = sqrt(tam).floor();
  late int columnas = (tam / filas).ceil();
  late List<int> gridSize = [filas, columnas];
  late int itemCount = tam;
  late List<String> selectedItems = wordList.sublist(0, itemCount);
  late List<String> items = List.from(selectedItems);
  late List<String> randomizedItems;
  late List<bool> revealed;
  late List<String> orderToFind;
  int currentIndex = 0;
  bool isPlaying = false;
  String message = "";
  int failCount = 0;

  @override
  void initState() {
    super.initState();
    randomizedItems = List.from(items)..shuffle();
    revealed = List.filled(items.length, true);
    orderToFind = List.from(items)..shuffle(); // Aleatoriza solo una vez al inicio
    _delayTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      setState(() {
        revealed = List.filled(items.length, false);
        startGame();
      });
      _delayTimer = null;
    });
  }

  void startGame() {
    currentIndex = 0;
    isPlaying = true;
    message = "Busca: ${orderToFind[currentIndex]}";
  }

  void handleTap(int index) {
    if (!isPlaying) return;

    String clicked = randomizedItems[index];
    if (clicked == orderToFind[currentIndex]) {
      setState(() {
        revealed[index] = true;
        currentIndex++;
        failCount = 0;
        if (currentIndex < orderToFind.length) {
          message = "Busca: ${orderToFind[currentIndex]}";
        } else {
          message = "🎉 ¡Ganaste!";
          isPlaying = false;
        }
      });
    } else {
      failCount++;
      // cancelar cualquier timer previo
      _delayTimer?.cancel();
      if (failCount >= 3) {
        setState(() {
          message = "🔎 Mostrando todos los items...";
          revealed = List.filled(items.length, true);
          isPlaying = false;
        });
        _delayTimer = Timer(const Duration(seconds: 3), () {
          if (!mounted) return;
          setState(() {
            revealed = List.filled(items.length, false);
            failCount = 0;
            startGame();
          });
          _delayTimer = null;
        });
      } else {
        setState(() {
          message = "❌ Error. Intenta de nuevo.";
        });
        _delayTimer = Timer(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          setState(() {
            // No se realatorizan los elementos del grid aquí
            revealed = List.filled(items.length, false);
            failCount = 0;
            startGame(); // Solo reinicia el índice, la secuencia se mantiene igual
          });
          _delayTimer = null;
        });
      }
    }
  }

  void restartGame() {
    // cancelar timer previo si lo hubiera
    _delayTimer?.cancel();
    setState(() {
      randomIndex = Random().nextInt(5); // 0 a 4
      print("Random index: $randomIndex");
      tam = tams[randomIndex];
      print("Tamaño del juego: $tam");
      filas = sqrt(tam).floor();
      columnas = (tam / filas).ceil();
      print("Filas: $filas, Columnas: $columnas");
      // Si no es cuadrado perfecto, en una sola linea
      if (filas * columnas < tam || (filas - columnas).abs() > 1) {
        filas = 1;
        columnas = tam;
      }
      gridSize = [filas, columnas];
      print("Grid size: $gridSize");
      itemCount = tam;
      selectedItems = wordList.sublist(0, itemCount);
      items = List.from(selectedItems)..shuffle();
      randomizedItems = List.from(items)..shuffle();
      revealed = List.filled(items.length, true);
      orderToFind = List.from(items)..shuffle();
      currentIndex = 0;
      isPlaying = false;
      message = "";
      failCount = 0;
    });
    _delayTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        revealed = List.filled(items.length, false);
        startGame();
      });
      _delayTimer = null;
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: const Text('🧠 Juego de Memoria'),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          if(!isPlaying && message == "🎉 ¡Ganaste!")
            ElevatedButton(
              onPressed: restartGame,
              child: const Text("Reiniciar Juego"),
            ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: randomizedItems.length,
              itemBuilder: (context, index) {
                bool show = revealed[index];
                return GestureDetector(
                  onTap: () => handleTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: show ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        show ? randomizedItems[index] : '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
