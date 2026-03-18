import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'generador_niveles.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Acelerómetro Pinguino',
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFFFEBCD),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      ),
      home: const JuegoPage(),
    );
  }
}

enum EstadoJuego { menu, jugando, gameOver, victoria }

class JuegoPage extends StatefulWidget {
  const JuegoPage({super.key});

  @override
  State<JuegoPage> createState() => _JuegoPageState();
}

class _JuegoPageState extends State<JuegoPage> {
  // Variables del jugador
  double posX = 0.0;
  double posY = 0.0;
  final double tamanioJugador = 45.0;

  double inclinacionX = 0.0;
  double inclinacionY = 0.0;
  final double velocidadJuego = 2.0;

  // Variables del nivel
  Rect metaRect = const Rect.fromLTWH(0, 0, 0, 0);
  List<Rect> obstaculos = [];
  bool nivelInicializado = false;

  EstadoJuego _estado = EstadoJuego.menu;

  StreamSubscription<AccelerometerEvent>? _acelerometroSubscription;
  Timer? _bucleJuego;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!nivelInicializado) {
      nivelInicializado = true;
    }
  }

  void _prepararNuevoNivel() {
    final size = MediaQuery.of(context).size;

    metaRect = Rect.fromLTWH(size.width / 2 - 35, size.height - 150, 70, 70);
    obstaculos = GeneradorNiveles.generarObstaculos(size, 6);
    Offset posJugador = GeneradorNiveles.generarPosicionJugador(
      size,
      tamanioJugador,
    );
    posX = posJugador.dx;
    posY = posJugador.dy;
    inclinacionX = 0.0;
    inclinacionY = 0.0;
  }

  void _iniciarSensor() {
    _acelerometroSubscription?.cancel();
    _bucleJuego?.cancel();

    _acelerometroSubscription = accelerometerEventStream().listen((
      AccelerometerEvent event,
    ) {
      inclinacionX = event.x;
      inclinacionY = event.y;
    });

    _bucleJuego = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (_estado != EstadoJuego.jugando || !mounted) return;

      setState(() {
        final size = MediaQuery.of(context).size;

        double nextX = posX - (inclinacionX * velocidadJuego);
        double nextY = posY + (inclinacionY * velocidadJuego);

        if (nextX < 0) nextX = 0;
        if (nextY < 0) nextY = 0;
        if (nextX > size.width - tamanioJugador)
          nextX = size.width - tamanioJugador;
        if (nextY > size.height - tamanioJugador)
          nextY = size.height - tamanioJugador;

        // Cajas VISUALES originales
        Rect rectProximoTotal = Rect.fromLTWH(
          nextX,
          nextY,
          tamanioJugador,
          tamanioJugador,
        );

        // --- CORRECCIÓN: Ajuste de colisiones "perdonavidas" ---
        // Definimos un margen de perdón. Las cajas matemáticas de colisión
        // serán más pequeñas que las imágenes visuales para perdonar los rincones transparentes.
        final double collisionMargin = 12.0;

        bool chocaEstrella = obstaculos.any((obs) {
          // Encogemos matemáticamente la caja del pingüino
          final shrunkenPlayer = rectProximoTotal.inflate(-collisionMargin);
          // Encogemos matemáticamente la caja de la estrella
          final shrunkenStar = obs.inflate(-collisionMargin);
          return shrunkenPlayer.overlaps(shrunkenStar);
        });

        if (chocaEstrella) {
          _estado = EstadoJuego.gameOver;
        } else {
          posX = nextX;
          posY = nextY;
        }

        if (rectProximoTotal.overlaps(metaRect)) {
          _estado = EstadoJuego.victoria;
        }
      });
    });
  }

  void iniciarOReintentarJuego() {
    _prepararNuevoNivel();
    setState(() {
      _estado = EstadoJuego.jugando;
    });
    _iniciarSensor();
  }

  void volverAlMenu() {
    _acelerometroSubscription?.cancel();
    _bucleJuego?.cancel();
    setState(() {
      _estado = EstadoJuego.menu;
    });
  }

  @override
  void dispose() {
    _acelerometroSubscription?.cancel();
    _bucleJuego?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Laberinto Pinguino',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _estado == EstadoJuego.menu
          ? _construirMenu()
          : _construirPantallaJuego(),
    );
  }

  Widget _construirMenu() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/pinguino/png/pinguino.png',
            width: 100,
            height: 100,
          ),
          const SizedBox(height: 20),
          const Text(
            'Laberinto Pinguino',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 50),
          ElevatedButton.icon(
            onPressed: iniciarOReintentarJuego,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar Juego', style: TextStyle(fontSize: 20)),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirPantallaJuego() {
    return Stack(
      children: [
        Container(color: const Color(0xFFFFEBCD)),

        Positioned(
          top: metaRect.top,
          left: metaRect.left,
          child: Container(
            width: metaRect.width,
            height: metaRect.height,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.transparent,
              border: Border.all(color: Colors.black, width: 2),
            ),
          ),
        ),

        ...obstaculos.map(
          (obs) => Positioned(
            top: obs.top,
            left: obs.left,
            child: Image.asset(
              'assets/obstaculos/estrella.png',
              width: obs.width,
              height: obs.height,
              fit: BoxFit.contain,
            ),
          ),
        ),

        Positioned(
          top: posY,
          left: posX,
          child: Transform.rotate(
            angle: atan2(inclinacionY, inclinacionX),
            child: Image.asset(
              'assets/pinguino/png/pinguino.png',
              width: tamanioJugador,
              height: tamanioJugador,
              fit: BoxFit.contain,
            ),
          ),
        ),

        // Menús flotantes (Victoria o Derrota)
        if (_estado == EstadoJuego.gameOver || _estado == EstadoJuego.victoria)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _estado == EstadoJuego.victoria
                      ? Colors.green
                      : Colors.red,
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _estado == EstadoJuego.victoria
                        ? Icons.emoji_events
                        : Icons.dangerous,
                    color: _estado == EstadoJuego.victoria
                        ? Colors.green
                        : Colors.red,
                    size: 60,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _estado == EstadoJuego.victoria
                        ? '¡Nivel Superado!'
                        : '¡Destruido!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _estado == EstadoJuego.victoria
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 25),

                  if (_estado == EstadoJuego.victoria)
                    ElevatedButton.icon(
                      onPressed: iniciarOReintentarJuego,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text(
                        'Siguiente Nivel',
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 15,
                        ),
                      ),
                    )
                  else
                    Column(
                      children: [
                        ElevatedButton.icon(
                          onPressed: iniciarOReintentarJuego,
                          icon: const Icon(Icons.refresh),
                          label: const Text(
                            'Reintentar Nivel',
                            style: TextStyle(fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: volverAlMenu,
                          icon: const Icon(Icons.home, color: Colors.black87),
                          label: const Text(
                            'Ir al inicio',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
