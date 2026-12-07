import 'package:flutter/material.dart';

void main() => runApp(const FoodKcalApp());

/// Placeholder v0.0 — rutas futuras:
/// - app://log/scan (cámara)
/// - app://log/text (texto + mic → LLM)
/// - app://fridge/photo (foto refri)
class FoodKcalApp extends StatelessWidget {
  const FoodKcalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Food Kcal v0.0'))),
    );
  }
}
