# 🐧 Juego de Laberinto con Acelerómetro (Flutter)

Un videojuego casual desarrollado en Flutter que utiliza los sensores del dispositivo (acelerómetro) para controlar el movimiento de un personaje en la pantalla. 

El objetivo del juego es inclinar el teléfono para guiar al pingüino hasta la meta circular, evitando colisionar con los obstáculos (estrellas) que se generan de forma aleatoria en cada partida.

## ✨ Características Principales

* **Controles por Movimiento:** Integración con el paquete `sensors_plus` para leer los datos del eje X e Y en tiempo real y traducirlos en movimiento físico dentro del juego.
* **Game Loop a 60 FPS:** Implementación de un bucle de juego (Game Loop) utilizando `Timer.periodic` para separar la lectura de los sensores de la actualización visual, garantizando un movimiento fluido y sin tirones.
* **Física y Colisiones:** Sistema de "bounding boxes" con ajuste de márgenes (inflado negativo) para permitir colisiones más precisas y justas, perdonando los bordes transparentes de los assets gráficos.
* **Generación Procedimental:** Posicionamiento aleatorio del jugador y los obstáculos en cada nuevo nivel mediante cálculos matemáticos basados en las dimensiones dinámicas de la pantalla (`MediaQuery`).
* **Gestión de Estados:** Control de flujo del juego (Menú, Jugando, Victoria, Derrota) manejando la suscripción a los sensores de forma eficiente para evitar fugas de memoria (Memory Leaks).

## 🛠️ Tecnologías Utilizadas

* **Framework:** Flutter
* **Lenguaje:** Dart
* **Paquetes de terceros:** `sensors_plus` (para la lectura del hardware).

## 🚀 Instalación y Ejecución

Dado que este repositorio contiene únicamente el código fuente y los assets para mantener un historial limpio, sigue estos pasos para ejecutarlo en tu máquina:

1. Clona este repositorio:
   ```bash
   git clone [https://github.com/luisFerHerna/acelerometro-juego.git](https://github.com/luisFerHerna/acelerometro-juego.git)
   ```
2. Navega a la carpeta del proyecto:

   ```bash
   cd acelerometro-juego
   ```
3. Reconstruye los archivos de las plataformas (Android/iOS/Linux) ejecutando:

   ```bash
   flutter create .
   ```
4. Descarga las dependencias:

   ```bash
   flutter pub get
   ```

5. Ejecuta el proyecto en tu emulador o dispositivo físico:

   ```bash
   flutter run
   ```
