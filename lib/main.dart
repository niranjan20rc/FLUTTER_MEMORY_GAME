import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const MemoryGameApp());
}

class MemoryGameApp extends StatelessWidget {
  const MemoryGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Card Game',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const MemoryGame(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key});

  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  final List<String> _emojis = ["🍎", "🍌", "🍇", "🍓", "🍉", "🍍"];
  late List<_CardModel> _cards;
  _CardModel? _firstFlipped;
  bool _waiting = false;

  int _turns = 0;
  int _matches = 0;
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    final List<String> pairs = List.from(_emojis)..addAll(_emojis);
    pairs.shuffle(Random());

    _cards = pairs.map((e) => _CardModel(content: e)).toList();

    _firstFlipped = null;
    _waiting = false;
    _turns = 0;
    _matches = 0;
    _seconds = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds++);
    });

    setState(() {});
  }

  void _onCardTap(_CardModel card) async {
    if (_waiting || card.isFlipped || card.isMatched) return;
    setState(() => card.isFlipped = true);
    
    if (_firstFlipped == null) {
      _firstFlipped = card;
    } else {
      _turns++;
      if (_firstFlipped!.content == card.content) {
        // Match found
        setState(() {
          _firstFlipped!.isMatched = true;
          card.isMatched = true;
          _matches++;
          _firstFlipped = null;
        });
      } else {
        // Not a match → flip back
        _waiting = true;
        await Future.delayed(const Duration(seconds: 1));
        setState(() {
          _firstFlipped!.isFlipped = false;
          card.isFlipped = false;
          _firstFlipped = null;
          _waiting = false;
        });
      }
    }

    if (_allMatched) {
      _timer?.cancel();
      setState(() {});
    }
  }

  bool get _allMatched => _cards.every((c) => c.isMatched);

  double get _accuracy => _turns == 0 ? 0 : (_matches / _turns) * 100;

  String get _formattedTime {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  @override
  Widget build(BuildContext context) {
    // Responsive card size
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth < 400
        ? 2
        : screenWidth < 700
            ? 3
            : 4;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Memory Card Game"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _startNewGame,
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text("Turns: $_turns", style: const TextStyle(fontSize: 18)),
                Text("Accuracy: ${_accuracy.toStringAsFixed(1)}%",
                    style: const TextStyle(fontSize: 18)),
                Text("Time: $_formattedTime",
                    style: const TextStyle(fontSize: 18)),
              ],
            ),
          ),
          if (_allMatched)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("🎉 You Win! 🎉",
                  style: Theme.of(context).textTheme.headlineSmall),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _cards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final card = _cards[index];
                return GestureDetector(
                  onTap: () => _onCardTap(card),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: card.isFlipped || card.isMatched
                          ? Colors.teal.shade100
                          : Colors.teal,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: card.isFlipped || card.isMatched
                        ? Text(card.content,
                            style: const TextStyle(fontSize: 32))
                        : const Icon(Icons.help,
                            color: Colors.white, size: 32),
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

class _CardModel {
  final String content;
  bool isFlipped;
  bool isMatched;

  _CardModel({
    required this.content,
    this.isFlipped = false,
    this.isMatched = false,
  });
}
