import 'dart:math';
import 'package:flutter/material.dart';

class GeneradorNiveles {
  static final Random _random = Random();

  // Ahora genera al jugador en la parte SUPERIOR
  static Offset generarPosicionJugador(Size screenSize, double tamanioJugador) {
    double minY = 50.0; // Margen superior
    double maxY =
        screenSize.height * 0.20; // Solo en el 20% superior de la pantalla

    double x = _random.nextDouble() * (screenSize.width - tamanioJugador);
    double y = minY + _random.nextDouble() * (maxY - minY);

    return Offset(x, y);
  }

  // Genera los obstáculos en el centro de la pantalla
  static List<Rect> generarObstaculos(Size screenSize, int cantidad) {
    List<Rect> obstaculos = [];

    // Zona central: debajo del jugador y arriba de la meta
    double minY = screenSize.height * 0.25;
    double maxY = screenSize.height * 0.75;

    for (int i = 0; i < cantidad; i++) {
      double width = _random.nextDouble() * 100 + 50;
      double height = _random.nextDouble() * 30 + 20;

      double x = _random.nextDouble() * (screenSize.width - width);
      double y = minY + _random.nextDouble() * (maxY - minY);

      obstaculos.add(Rect.fromLTWH(x, y, width, height));
    }
    return obstaculos;
  }
}
