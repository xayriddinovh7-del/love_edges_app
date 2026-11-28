import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LoveEdgesApp());
}

class LoveEdgesApp extends StatefulWidget {
  const LoveEdgesApp({super.key});

  @override
  State<LoveEdgesApp> createState() => _LoveEdgesAppState();
}

class _LoveEdgesAppState extends State<LoveEdgesApp> {
  int _activeScene = 0; // Birinchi bo'lib yurakcha bo'limi ochiladi
  bool _panel3Unlocked = false; // 2-panel bosilganda 3-panel tayyor bo'lib chiqadi
  bool _showControls = true;
  Key _sceneKey = UniqueKey();
  final ScrollController _menuScrollCtrl = ScrollController();

  @override
  void dispose() {
    _menuScrollCtrl.dispose();
    super.dispose();
  }

  void _restartCurrentScene() {
    setState(() {
      _sceneKey = UniqueKey();
    });
  }

  void _selectScene(int index) {
    final shouldUnlockPanel3 = index >= 1 && !_panel3Unlocked;
    if (_activeScene != index || shouldUnlockPanel3) {
      setState(() {
        _activeScene = index;
        if (index >= 1) {
          _panel3Unlocked = true;
        }
        _sceneKey = UniqueKey();
      });
      if (index == 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_menuScrollCtrl.hasClients) {
            _menuScrollCtrl.animateTo(
              _menuScrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qo\'lida Bolasi Bilan Ona & Urayotgan Qor Yuragi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF08050F),
      ),
      home: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        autofocus: true,
        onKeyEvent: (event) {
          if (event is KeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.digit1) {
              _selectScene(0);
            } else if (event.logicalKey == LogicalKeyboardKey.digit2) {
              _selectScene(1);
            } else if (event.logicalKey == LogicalKeyboardKey.digit3) {
              _selectScene(2);
            } else if (event.logicalKey == LogicalKeyboardKey.keyR ||
                event.logicalKey == LogicalKeyboardKey.space) {
              _restartCurrentScene();
            } else if (event.logicalKey == LogicalKeyboardKey.keyH) {
              setState(() => _showControls = !_showControls);
            }
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: KeyedSubtree(
                  key: _sceneKey,
                  child: _buildCurrentScene(),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                top: _showControls ? 16 : -80,
                left: 12,
                right: 12,
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xCC120F24),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ScrollConfiguration(
                      behavior: const MaterialScrollBehavior().copyWith(
                        dragDevices: {
                          ui.PointerDeviceKind.touch,
                          ui.PointerDeviceKind.mouse,
                          ui.PointerDeviceKind.trackpad,
                        },
                      ),
                      child: SingleChildScrollView(
                        controller: _menuScrollCtrl,
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _menuButton(
                              index: 0,
                              icon: Icons.favorite,
                              label: 'Urayotgan Qor Yuragi',
                              active: _activeScene == 0,
                            ),
                            const SizedBox(width: 8),
                            _menuButton(
                              index: 1,
                              icon: Icons.child_care,
                              label: 'Qo\'lida Bolali Ona',
                              active: _activeScene == 1,
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 380),
                              curve: Curves.easeOutCubic,
                              child: _panel3Unlocked
                                  ? AnimatedOpacity(
                                      duration:
                                          const Duration(milliseconds: 380),
                                      opacity: 1.0,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(width: 8),
                                          _menuButton(
                                            index: 2,
                                            icon: Icons.auto_awesome,
                                            label:
                                                'Qor Bo\'roni (Oila: Ota, Ona & Bola)',
                                            active: _activeScene == 2,
                                          ),
                                        ],
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              width: 1,
                              height: 24,
                              color: Colors.white24,
                            ),
                            IconButton(
                              tooltip: 'Qayta boshlash (R / Space / Bosish)',
                              icon: const Icon(Icons.refresh,
                                  size: 20, color: Colors.white70),
                              onPressed: _restartCurrentScene,
                            ),
                            IconButton(
                              tooltip: 'Menyuni yashirish (H)',
                              icon: const Icon(Icons.visibility_off_outlined,
                                  size: 19, color: Colors.white70),
                              onPressed: () =>
                                  setState(() => _showControls = false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!_showControls)
                Positioned(
                  top: 14,
                  right: 14,
                  child: FloatingActionButton.small(
                    tooltip: 'Menyuni ko\'rsatish (H)',
                    backgroundColor: const Color(0x991A1433),
                    foregroundColor: Colors.white70,
                    elevation: 2,
                    onPressed: () => setState(() => _showControls = true),
                    child: const Icon(Icons.tune, size: 18),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuButton({
    required int index,
    required IconData icon,
    required String label,
    required bool active,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _selectScene(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFE9A93B).withValues(alpha: 0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? const Color(0xFFE9A93B) : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? const Color(0xFFFFD580) : Colors.white60,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? Colors.white : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentScene() {
    switch (_activeScene) {
      case 0:
        return const LoveScreen();
      case 1:
        return const FamilySparkleScene();
      case 2:
      default:
        return const FamilyVortexScene();
    }
  }
}

const bg = Color.fromRGBO(8, 5, 15, 1);
const double kW = 720;
const double kH = 1280;

const List<List<int>> palette = [
  [255, 165, 205],
  [205, 165, 255],
  [145, 210, 255],
  [255, 215, 175],
  [255, 190, 225],
];

Color _col(List<int> c, double a) =>
    Color.fromRGBO(c[0], c[1], c[2], a.clamp(0.0, 1.0).toDouble());

void _drawSparkle(Canvas canvas, double x, double y, List<int> color,
    double size, double alpha) {
  final line = Paint()
    ..color = _col(color, alpha)
    ..strokeWidth = 1.3
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(Offset(x - size, y), Offset(x + size, y), line);
  canvas.drawLine(Offset(x, y - size), Offset(x, y + size), line);
  final d = size * 0.6;
  canvas.drawLine(
      Offset(x - d, y - d), Offset(x + d, y + d), line..strokeWidth = 0.9);
  canvas.drawLine(Offset(x - d, y + d), Offset(x + d, y - d), line);
  canvas.drawCircle(Offset(x, y), size * 0.28,
      Paint()..color = Color.fromRGBO(255, 255, 255, alpha));
}

double _heartbeatPulse(double t) {
  const period = 0.88;
  final tau = (t % period) / period;

  if (tau < 0.14) {
    return sin(tau / 0.14 * pi) * 0.75;
  }
  if (tau < 0.18) {
    return 0.0;
  }
  if (tau < 0.34) {
    return sin((tau - 0.18) / 0.16 * pi) * 1.0;
  }
  return 0.0;
}

void _paintSparkleHeart(
  Canvas canvas,
  double cx,
  double cy,
  double scale,
  double t,
  double alpha,
  int colorOffset,
  double pulse, {
  int steps = 48,
}) {
  final glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4.2;

  final dotPaint = Paint()..style = PaintingStyle.fill;

  for (var i = 0; i < steps; i++) {
    final a = (i / steps) * 2 * pi;
    final hx = 16 * pow(sin(a), 3);
    final hy = -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a));
    final px = cx + hx * scale;
    final py = cy + hy * scale;

    final c = palette[(i + colorOffset) % 5];
    final twinkle = (0.75 + 0.25 * sin(t * 3.5 + a * 3.0)).clamp(0.2, 1.0);
    final aTot = (alpha * twinkle).clamp(0.05, 1.0);

    glowPaint.color = _col(c, 0.14 * aTot);
    canvas.drawCircle(Offset(px, py), 4.2, glowPaint);

    dotPaint.color = _col(c, 0.95 * aTot);
    canvas.drawCircle(Offset(px, py), 1.25, dotPaint);

    if ((i == 0 ||
            i == steps ~/ 4 ||
            i == steps ~/ 2 ||
            i == (3 * steps) ~/ 4) &&
        (pulse > 0.4 || twinkle > 0.85)) {
      _drawSparkle(canvas, px, py, c, 3.6 + 1.2 * pulse, aTot);
    }
  }
}

void _drawFloatingSideHearts(
    Canvas canvas, double t, double alpha, double pulse) {
  final leftHearts = [
    _SideHeartDef(x: 95, y: 360, scale: 2.8, speed: 1.8, phase: 0.0),
    _SideHeartDef(x: 140, y: 520, scale: 2.2, speed: 2.3, phase: 1.2),
    _SideHeartDef(x: 85, y: 680, scale: 3.2, speed: 1.6, phase: 2.4),
    _SideHeartDef(x: 130, y: 840, scale: 2.0, speed: 2.0, phase: 3.6),
  ];

  final rightHearts = [
    _SideHeartDef(x: 625, y: 340, scale: 3.0, speed: 1.9, phase: 0.8),
    _SideHeartDef(x: 580, y: 500, scale: 2.4, speed: 2.4, phase: 1.9),
    _SideHeartDef(x: 635, y: 660, scale: 3.4, speed: 1.7, phase: 2.7),
    _SideHeartDef(x: 590, y: 820, scale: 2.2, speed: 2.1, phase: 0.5),
  ];

  for (final sh in [...leftHearts, ...rightHearts]) {
    final floatY = sin(t * sh.speed + sh.phase) * 8.0;
    final floatX = cos(t * sh.speed * 0.7 + sh.phase) * 3.0;

    final sideScale = sh.scale * (1.0 + 0.14 * pulse);

    _paintSparkleHeart(
      canvas,
      sh.x + floatX,
      sh.y + floatY,
      sideScale,
      t,
      alpha,
      (sh.x > 300) ? 1 : 3,
      pulse,
      steps: 32,
    );
    _paintSparkleHeart(
      canvas,
      sh.x + floatX,
      sh.y + floatY,
      sideScale * 0.58,
      t,
      alpha * 0.9,
      (sh.x > 300) ? 2 : 4,
      pulse,
      steps: 24,
    );
  }
}

class _SideHeartDef {
  final double x, y, scale, speed, phase;
  const _SideHeartDef({
    required this.x,
    required this.y,
    required this.scale,
    required this.speed,
    required this.phase,
  });
}

class _HeartDustParticle {
  final double angle;
  final double dist;
  final double speed;
  final double size;
  final int colorIndex;
  final double phase;

  _HeartDustParticle({
    required this.angle,
    required this.dist,
    required this.speed,
    required this.size,
    required this.colorIndex,
    required this.phase,
  });
}

class LoveScreen extends StatefulWidget {
  const LoveScreen({super.key});

  @override
  State<LoveScreen> createState() => _LoveScreenState();
}

class _LoveScreenState extends State<LoveScreen>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  final List<_HeartDustParticle> _dustParticles = [];

  @override
  void initState() {
    super.initState();
    final r = Random(42);
    for (var i = 0; i < 90; i++) {
      _dustParticles.add(_HeartDustParticle(
        angle: r.nextDouble() * 2 * pi,
        dist: 50 + r.nextDouble() * 300,
        speed: 0.6 + r.nextDouble() * 1.8,
        size: 1.1 + r.nextDouble() * 2.5,
        colorIndex: r.nextInt(5),
        phase: r.nextDouble() * 2 * pi,
      ));
    }

    _ticker = createTicker((d) {
      _time.value = d.inMicroseconds / 1e6;
    })
      ..start();
  }

  void _restart() {
    _time.value = 0;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _restart,
      behavior: HitTestBehavior.opaque,
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _BeatingHeartsPainter(_time, _dustParticles),
        ),
      ),
    );
  }
}

class _BeatingHeartsPainter extends CustomPainter {
  final ValueListenable<double> time;
  final List<_HeartDustParticle> dustParticles;
  _BeatingHeartsPainter(this.time, this.dustParticles) : super(repaint: time);

  static const String kQuote = 'May Your Love Never End.';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final s = min(size.width / kW, size.height / kH);
    canvas.save();
    canvas.translate((size.width - kW * s) / 2, (size.height - kH * s) / 2);
    canvas.scale(s);

    final t = time.value;
    final pulse = _heartbeatPulse(t);

    const cx = kW / 2;
    const cy = 520.0;

    const waveCount = 6;
    for (var i = 0; i < waveCount; i++) {
      final wavePhase = ((t * 0.45 + i / waveCount) % 1.0);
      final easeP = Curves.easeOutCubic.transform(wavePhase);
      final waveScale = ui.lerpDouble(2.8, 25.5, easeP)! * (1.0 + 0.15 * pulse);

      double waveAlpha;
      if (wavePhase < 0.12) {
        waveAlpha = wavePhase / 0.12;
      } else if (wavePhase > 0.65) {
        waveAlpha = (1.0 - (wavePhase - 0.65) / 0.35).clamp(0.0, 1.0);
      } else {
        waveAlpha = 1.0;
      }

      final colorOffset = (i + (t * 0.6).floor()) % 5;
      _paintSparkleHeart(
        canvas,
        cx,
        cy,
        waveScale,
        t,
        waveAlpha * 0.95,
        colorOffset,
        pulse,
        steps: 48,
      );
    }

    final coreScale = 4.6 * (1.0 + 0.22 * pulse);

    _paintSparkleHeart(canvas, cx, cy, coreScale, t, 1.0, 0, pulse, steps: 44);
    _paintSparkleHeart(canvas, cx, cy, coreScale * 0.68, t, 0.95, 2, pulse,
        steps: 36);
    _paintSparkleHeart(canvas, cx, cy, coreScale * 0.38, t, 0.9, 4, pulse,
        steps: 24);

    final centerAura = Paint()
      ..color = const Color(0xFFFFA5CD).withValues(alpha: 0.18 + 0.18 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(const Offset(cx, cy - 8), coreScale * 14.0, centerAura);

    _drawFloatingSideHearts(canvas, t, 0.95, pulse);

    final dustPaint = Paint()..style = PaintingStyle.fill;
    for (final d in dustParticles) {
      final curDist = d.dist + (pulse * 25.0 * (1 - d.dist / 350));
      final px = cx + cos(d.angle) * curDist;
      final py = cy + sin(d.angle) * curDist * 1.15;

      final twinkle =
          (0.6 + 0.4 * sin(t * 3.0 * d.speed + d.phase)).clamp(0.1, 1.0);
      final c = palette[d.colorIndex];

      dustPaint.color = _col(c, twinkle * 0.85);
      canvas.drawCircle(Offset(px, py), d.size, dustPaint);

      if (twinkle > 0.88 && pulse > 0.5) {
        _drawSparkle(canvas, px, py, c, 3.0, twinkle);
      }
    }

    final e = (0.82 + 0.18 * pulse).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: kQuote,
        style: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: const ['Times New Roman', 'serif'],
          fontStyle: FontStyle.italic,
          fontSize: 34,
          color: Color.fromRGBO(255, 235, 245, e),
          shadows: [
            Shadow(
              color: const Color(0xFFFFA5CD).withValues(alpha: 0.75 * e),
              blurRadius: 18 + 8 * pulse,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((kW - tp.width) / 2, kH - 105));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BeatingHeartsPainter old) => true;
}

class _ContourPoint {
  final double x, y;
  final int colorIndex;
  final double phase;
  final bool hasSparkle;

  _ContourPoint({
    required this.x,
    required this.y,
    required this.colorIndex,
    required this.phase,
    required this.hasSparkle,
  });
}

List<_ContourPoint> _generateFamilyContourPoints(Random r,
    {bool includeFather = false}) {
  final pts = <_ContourPoint>[];

  void addCubic(Offset p0, Offset p1, Offset p2, Offset p3,
      {int count = 45, double wobble = 0.5}) {
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final x = pow(1 - t, 3) * p0.dx +
          3 * pow(1 - t, 2) * t * p1.dx +
          3 * (1 - t) * pow(t, 2) * p2.dx +
          pow(t, 3) * p3.dx +
          (r.nextDouble() - 0.5) * wobble;
      final y = pow(1 - t, 3) * p0.dy +
          3 * pow(1 - t, 2) * t * p1.dy +
          3 * (1 - t) * pow(t, 2) * p2.dy +
          pow(t, 3) * p3.dy +
          (r.nextDouble() - 0.5) * wobble;
      pts.add(_ContourPoint(
        x: x,
        y: y,
        colorIndex: pts.length % 5,
        phase: r.nextDouble() * 2 * pi,
        hasSparkle: r.nextInt(15) == 0,
      ));
    }
  }

  void addQuad(Offset p0, Offset p1, Offset p2,
      {int count = 30, double wobble = 0.5}) {
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final x = pow(1 - t, 2) * p0.dx +
          2 * (1 - t) * t * p1.dx +
          pow(t, 2) * p2.dx +
          (r.nextDouble() - 0.5) * wobble;
      final y = pow(1 - t, 2) * p0.dy +
          2 * (1 - t) * t * p1.dy +
          pow(t, 2) * p2.dy +
          (r.nextDouble() - 0.5) * wobble;
      pts.add(_ContourPoint(
        x: x,
        y: y,
        colorIndex: pts.length % 5,
        phase: r.nextDouble() * 2 * pi,
        hasSparkle: r.nextInt(15) == 0,
      ));
    }
  }

  void addLine(Offset p0, Offset p1, {int count = 12}) {
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      pts.add(_ContourPoint(
        x: ui.lerpDouble(p0.dx, p1.dx, t)! + (r.nextDouble() - 0.5) * 0.4,
        y: ui.lerpDouble(p0.dy, p1.dy, t)! + (r.nextDouble() - 0.5) * 0.4,
        colorIndex: pts.length % 5,
        phase: r.nextDouble() * 2 * pi,
        hasSparkle: r.nextInt(18) == 0,
      ));
    }
  }

  addCubic(
    const Offset(310, 310),
    const Offset(322, 332),
    const Offset(335, 355),
    const Offset(340, 368),
    count: 35,
  );
  addCubic(
    const Offset(340, 368),
    const Offset(343, 376),
    const Offset(352, 388),
    const Offset(358, 396),
    count: 25,
  );
  addQuad(
    const Offset(358, 396),
    const Offset(363, 400),
    const Offset(354, 405),
    count: 18,
  );
  addQuad(
    const Offset(354, 405),
    const Offset(348, 408),
    const Offset(345, 413),
    count: 14,
  );

  addCubic(
    const Offset(345, 413),
    const Offset(352, 417),
    const Offset(356, 421),
    const Offset(346, 425),
    count: 22,
  );
  addCubic(
    const Offset(346, 425),
    const Offset(353, 431),
    const Offset(348, 436),
    const Offset(340, 439),
    count: 22,
  );
  addCubic(
    const Offset(340, 439),
    const Offset(346, 448),
    const Offset(344, 458),
    const Offset(336, 464),
    count: 26,
  );
  addCubic(
    const Offset(336, 464),
    const Offset(318, 456),
    const Offset(294, 438),
    const Offset(278, 410),
    count: 40,
  );
  addCubic(
    const Offset(330, 466),
    const Offset(318, 492),
    const Offset(308, 520),
    const Offset(302, 545),
    count: 35,
  );

  addQuad(
    const Offset(328, 362),
    const Offset(338, 370),
    const Offset(346, 374),
    count: 20,
  );
  addLine(const Offset(336, 368), const Offset(340, 375), count: 8);
  addLine(const Offset(340, 371), const Offset(345, 379), count: 8);
  addLine(const Offset(344, 373), const Offset(349, 381), count: 8);

  addQuad(
    const Offset(320, 348),
    const Offset(332, 352),
    const Offset(344, 360),
    count: 22,
  );
  addCubic(
    const Offset(310, 310),
    const Offset(280, 275),
    const Offset(230, 260),
    const Offset(185, 290),
    count: 55,
  );
  addCubic(
    const Offset(185, 290),
    const Offset(155, 325),
    const Offset(148, 380),
    const Offset(156, 435),
    count: 50,
  );

  addCubic(
    const Offset(275, 275),
    const Offset(225, 245),
    const Offset(168, 255),
    const Offset(132, 305),
    count: 55,
  );
  addCubic(
    const Offset(132, 305),
    const Offset(118, 365),
    const Offset(125, 430),
    const Offset(135, 495),
    count: 55,
  );

  addCubic(
    const Offset(220, 250),
    const Offset(165, 235),
    const Offset(115, 255),
    const Offset(95, 310),
    count: 55,
  );
  addCubic(
    const Offset(95, 310),
    const Offset(85, 375),
    const Offset(98, 440),
    const Offset(112, 505),
    count: 55,
  );

  addCubic(
    const Offset(156, 435),
    const Offset(178, 500),
    const Offset(145, 565),
    const Offset(175, 635),
    count: 60,
  );
  addCubic(
    const Offset(175, 635),
    const Offset(145, 710),
    const Offset(170, 785),
    const Offset(145, 855),
    count: 65,
  );

  addCubic(
    const Offset(135, 495),
    const Offset(155, 560),
    const Offset(125, 630),
    const Offset(152, 705),
    count: 60,
  );
  addCubic(
    const Offset(152, 705),
    const Offset(122, 780),
    const Offset(148, 850),
    const Offset(128, 915),
    count: 65,
  );

  addCubic(
    const Offset(178, 550),
    const Offset(208, 580),
    const Offset(218, 620),
    const Offset(192, 645),
    count: 45,
  );
  addQuad(
    const Offset(192, 645),
    const Offset(168, 625),
    const Offset(175, 585),
    count: 35,
  );

  addCubic(
    const Offset(300, 325),
    const Offset(280, 360),
    const Offset(275, 405),
    const Offset(268, 455),
    count: 40,
  );

  addCubic(
    const Offset(228, 445),
    const Offset(205, 500),
    const Offset(185, 555),
    const Offset(175, 620),
    count: 50,
  );
  addCubic(
    const Offset(175, 620),
    const Offset(168, 705),
    const Offset(175, 795),
    const Offset(192, 885),
    count: 55,
  );

  addCubic(
    const Offset(255, 520),
    const Offset(305, 545),
    const Offset(365, 560),
    const Offset(425, 552),
    count: 55,
  );
  addQuad(
    const Offset(425, 552),
    const Offset(465, 542),
    const Offset(490, 528),
    count: 35,
  );
  addCubic(
    const Offset(490, 528),
    const Offset(512, 535),
    const Offset(520, 550),
    const Offset(502, 562),
    count: 30,
  );
  addCubic(
    const Offset(492, 538),
    const Offset(515, 548),
    const Offset(518, 562),
    const Offset(498, 570),
    count: 30,
  );
  addQuad(
    const Offset(488, 546),
    const Offset(508, 560),
    const Offset(492, 574),
    count: 25,
  );
  addQuad(
    const Offset(478, 532),
    const Offset(492, 542),
    const Offset(484, 554),
    count: 20,
  );

  addCubic(
    const Offset(205, 600),
    const Offset(225, 675),
    const Offset(270, 735),
    const Offset(335, 755),
    count: 60,
  );
  addCubic(
    const Offset(335, 755),
    const Offset(410, 745),
    const Offset(472, 705),
    const Offset(508, 645),
    count: 65,
  );
  addQuad(
    const Offset(508, 645),
    const Offset(525, 615),
    const Offset(515, 585),
    count: 30,
  );
  addQuad(
    const Offset(515, 585),
    const Offset(498, 575),
    const Offset(478, 585),
    count: 25,
  );
  addCubic(
    const Offset(380, 500),
    const Offset(372, 465),
    const Offset(385, 432),
    const Offset(410, 412),
    count: 40,
  );
  addQuad(
    const Offset(410, 412),
    const Offset(438, 415),
    const Offset(458, 432),
    count: 30,
  );
  addQuad(
    const Offset(458, 432),
    const Offset(465, 448),
    const Offset(458, 458),
    count: 20,
  );
  addQuad(
    const Offset(458, 458),
    const Offset(464, 468),
    const Offset(454, 473),
    count: 18,
  );
  addQuad(
    const Offset(454, 473),
    const Offset(458, 482),
    const Offset(450, 488),
    count: 16,
  );
  addCubic(
    const Offset(450, 488),
    const Offset(456, 502),
    const Offset(436, 516),
    const Offset(412, 520),
    count: 30,
  );

  addQuad(
    const Offset(435, 460),
    const Offset(446, 467),
    const Offset(452, 471),
    count: 16,
  );
  addLine(const Offset(442, 466), const Offset(445, 472), count: 6);
  addLine(const Offset(446, 468), const Offset(449, 474), count: 6);

  addQuad(
    const Offset(398, 480),
    const Offset(390, 468),
    const Offset(402, 460),
    count: 16,
  );
  addQuad(
    const Offset(402, 460),
    const Offset(408, 475),
    const Offset(400, 486),
    count: 16,
  );

  addQuad(
    const Offset(408, 412),
    const Offset(418, 398),
    const Offset(430, 410),
    count: 18,
  );

  addCubic(
    const Offset(400, 530),
    const Offset(380, 502),
    const Offset(358, 478),
    const Offset(344, 468),
    count: 35,
  );
  addQuad(
    const Offset(344, 468),
    const Offset(335, 460),
    const Offset(338, 452),
    count: 16,
  );
  addQuad(
    const Offset(342, 465),
    const Offset(336, 458),
    const Offset(340, 454),
    count: 14,
  );

  addCubic(
    const Offset(458, 432),
    const Offset(485, 460),
    const Offset(515, 510),
    const Offset(532, 570),
    count: 55,
  );
  addCubic(
    const Offset(532, 570),
    const Offset(535, 635),
    const Offset(515, 680),
    const Offset(465, 700),
    count: 55,
  );
  addCubic(
    const Offset(465, 700),
    const Offset(410, 690),
    const Offset(380, 635),
    const Offset(412, 520),
    count: 55,
  );

  const hx = 385.0;
  const hy = 398.0;
  for (double a = 0; a < 2 * pi; a += 0.08) {
    final x = 16 * pow(sin(a), 3);
    final y = -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a));
    pts.add(_ContourPoint(
      x: hx + x * 2.2 + (r.nextDouble() - 0.5) * 1.0,
      y: hy + y * 2.2 + (r.nextDouble() - 0.5) * 1.0,
      colorIndex: pts.length % 5,
      phase: r.nextDouble() * 2 * pi,
      hasSparkle: r.nextInt(8) == 0,
    ));
  }
  for (double a = 0; a < 2 * pi; a += 0.12) {
    final x = 16 * pow(sin(a), 3);
    final y = -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a));
    pts.add(_ContourPoint(
      x: hx + x * 1.2 + (r.nextDouble() - 0.5) * 0.8,
      y: hy + y * 1.2 + (r.nextDouble() - 0.5) * 0.8,
      colorIndex: pts.length % 5,
      phase: r.nextDouble() * 2 * pi,
      hasSparkle: r.nextInt(8) == 0,
    ));
  }
  if (includeFather) {
    addCubic(
      const Offset(454, 238),
      const Offset(446, 252),
      const Offset(438, 268),
      const Offset(430, 278),
      count: 26,
    );
    addCubic(
      const Offset(430, 278),
      const Offset(424, 289),
      const Offset(418, 298),
      const Offset(413, 306),
      count: 22,
    );
    addQuad(
      const Offset(413, 306),
      const Offset(408, 310),
      const Offset(415, 314),
      count: 16,
    );
    addQuad(
      const Offset(415, 314),
      const Offset(422, 316),
      const Offset(420, 321),
      count: 14,
    );
    addCubic(
      const Offset(420, 321),
      const Offset(414, 326),
      const Offset(418, 331),
      const Offset(426, 333),
      count: 18,
    );
    addCubic(
      const Offset(426, 333),
      const Offset(420, 339),
      const Offset(423, 344),
      const Offset(431, 347),
      count: 18,
    );
    addCubic(
      const Offset(431, 347),
      const Offset(426, 357),
      const Offset(433, 367),
      const Offset(444, 370),
      count: 24,
    );
    addCubic(
      const Offset(444, 370),
      const Offset(466, 363),
      const Offset(489, 348),
      const Offset(507, 325),
      count: 35,
    );
    addCubic(
      const Offset(448, 372),
      const Offset(462, 400),
      const Offset(476, 430),
      const Offset(490, 460),
      count: 32,
    );
    addCubic(
      const Offset(490, 460),
      const Offset(502, 485),
      const Offset(516, 515),
      const Offset(532, 540),
      count: 30,
    );

    addQuad(
      const Offset(442, 283),
      const Offset(433, 291),
      const Offset(424, 296),
      count: 18,
    );
    addLine(const Offset(435, 288), const Offset(433, 295), count: 6);
    addLine(const Offset(430, 291), const Offset(428, 298), count: 6);
    addLine(const Offset(426, 294), const Offset(424, 301), count: 6);
    addCubic(
      const Offset(456, 269),
      const Offset(446, 266),
      const Offset(434, 273),
      const Offset(423, 282),
      count: 22,
    );
    addCubic(
      const Offset(505, 305),
      const Offset(517, 313),
      const Offset(519, 329),
      const Offset(509, 339),
      count: 22,
    );
    addQuad(
      const Offset(509, 339),
      const Offset(499, 342),
      const Offset(497, 332),
      count: 16,
    );
    addQuad(
      const Offset(507, 316),
      const Offset(511, 325),
      const Offset(503, 329),
      count: 14,
    );

    addCubic(
      const Offset(454, 238),
      const Offset(462, 205),
      const Offset(440, 172),
      const Offset(412, 182),
      count: 45,
    );
    addCubic(
      const Offset(412, 182),
      const Offset(386, 194),
      const Offset(394, 224),
      const Offset(424, 230),
      count: 38,
    );
    addCubic(
      const Offset(462, 205),
      const Offset(486, 175),
      const Offset(518, 168),
      const Offset(544, 188),
      count: 48,
    );
    addCubic(
      const Offset(544, 188),
      const Offset(570, 208),
      const Offset(576, 242),
      const Offset(558, 274),
      count: 48,
    );
    addCubic(
      const Offset(438, 205),
      const Offset(468, 184),
      const Offset(508, 190),
      const Offset(538, 214),
      count: 42,
    );
    addCubic(
      const Offset(474, 220),
      const Offset(504, 208),
      const Offset(536, 224),
      const Offset(552, 254),
      count: 36,
    );
    addCubic(
      const Offset(558, 274),
      const Offset(550, 314),
      const Offset(539, 350),
      const Offset(522, 386),
      count: 42,
    );
    addCubic(
      const Offset(570, 248),
      const Offset(582, 292),
      const Offset(568, 342),
      const Offset(544, 382),
      count: 42,
    );
    addQuad(
      const Offset(474, 252),
      const Offset(490, 276),
      const Offset(500, 305),
      count: 24,
    );

    addCubic(
      const Offset(522, 386),
      const Offset(558, 396),
      const Offset(602, 414),
      const Offset(642, 436),
      count: 48,
    );
    addCubic(
      const Offset(642, 436),
      const Offset(670, 462),
      const Offset(680, 498),
      const Offset(672, 544),
      count: 46,
    );
    addCubic(
      const Offset(672, 544),
      const Offset(664, 614),
      const Offset(656, 694),
      const Offset(652, 784),
      count: 50,
    );
    addCubic(
      const Offset(652, 784),
      const Offset(648, 834),
      const Offset(640, 884),
      const Offset(630, 924),
      count: 45,
    );

    addCubic(
      const Offset(478, 432),
      const Offset(422, 420),
      const Offset(362, 424),
      const Offset(306, 438),
      count: 48,
    );
    addQuad(
      const Offset(306, 438),
      const Offset(276, 444),
      const Offset(254, 462),
      count: 28,
    );
    addCubic(
      const Offset(254, 462),
      const Offset(244, 476),
      const Offset(248, 492),
      const Offset(262, 496),
      count: 24,
    );
    addQuad(
      const Offset(262, 496),
      const Offset(276, 486),
      const Offset(272, 470),
      count: 20,
    );

    addCubic(
      const Offset(648, 484),
      const Offset(638, 550),
      const Offset(612, 620),
      const Offset(582, 680),
      count: 50,
    );
    addCubic(
      const Offset(582, 680),
      const Offset(556, 730),
      const Offset(522, 760),
      const Offset(480, 770),
      count: 48,
    );
    addQuad(
      const Offset(480, 770),
      const Offset(450, 766),
      const Offset(434, 752),
      count: 26,
    );
    addQuad(
      const Offset(434, 752),
      const Offset(436, 740),
      const Offset(458, 744),
      count: 20,
    );

    const fhx = 422.0;
    const fhy = 232.0;
    for (double a = 0; a < 2 * pi; a += 0.1) {
      final x = 16 * pow(sin(a), 3);
      final y = -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a));
      pts.add(_ContourPoint(
        x: fhx + x * 1.5 + (r.nextDouble() - 0.5) * 0.8,
        y: fhy + y * 1.5 + (r.nextDouble() - 0.5) * 0.8,
        colorIndex: pts.length % 5,
        phase: r.nextDouble() * 2 * pi,
        hasSparkle: r.nextInt(6) == 0,
      ));
    }
  }

  for (var i = 0; i < 90; i++) {
    final ang = r.nextDouble() * 2 * pi;
    final dist = 90 + r.nextDouble() * 270;
    pts.add(_ContourPoint(
      x: 360 + cos(ang) * dist,
      y: 520 + sin(ang) * dist * 1.25,
      colorIndex: r.nextInt(5),
      phase: r.nextDouble() * 2 * pi,
      hasSparkle: r.nextInt(4) == 0,
    ));
  }

  return pts;
}

class FamilySparkleScene extends StatefulWidget {
  const FamilySparkleScene({super.key});

  @override
  State<FamilySparkleScene> createState() => _FamilySparkleSceneState();
}

class _FamilySparkleSceneState extends State<FamilySparkleScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _includeFather = false;
  late List<_ContourPoint> _points;

  @override
  void initState() {
    super.initState();
    _points =
        _generateFamilyContourPoints(Random(42), includeFather: _includeFather);
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
  }

  void _toggleFather() {
    setState(() {
      _includeFather = !_includeFather;
      _points = _generateFamilyContourPoints(Random(42),
          includeFather: _includeFather);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _c.reset();
        _c.repeat();
      },
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          SizedBox.expand(
            child: CustomPaint(
              painter:
                  _FamilySparklePainter(_c, _points, hasFather: _includeFather),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: InkWell(
                onTap: _toggleFather,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _includeFather ? Icons.people_alt : Icons.person_add,
                        size: 16,
                        color: const Color(0xFFFFD580),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _includeFather
                            ? 'To\'liq Oila (Ota, Ona & Bola)'
                            : 'Otani ham qo\'shish',
                        style: const TextStyle(
                          color: Color(0xFFF4F8FF),
                          fontSize: 13,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilySparklePainter extends CustomPainter {
  final Animation<double> anim;
  final List<_ContourPoint> points;
  final bool hasFather;
  _FamilySparklePainter(this.anim, this.points, {this.hasFather = false})
      : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final s = min(size.width / kW, size.height / kH);
    canvas.save();
    canvas.translate((size.width - kW * s) / 2, (size.height - kH * s) / 2);
    canvas.scale(s);

    final t = anim.value;
    final pulse = _heartbeatPulse(t * 8);

    const waveCount = 4;
    for (var i = 0; i < waveCount; i++) {
      final p = ((t * 2.0 + i / waveCount) % 1.0);
      final scale =
          ui.lerpDouble(5.0, 22.0, Curves.easeOutCubic.transform(p))! *
              (1.0 + 0.12 * pulse);
      final alpha = (p < 0.15 ? p / 0.15 : (p > 0.7 ? (1.0 - p) / 0.3 : 1.0))
          .clamp(0.0, 1.0);
      _paintSparkleHeart(
        canvas,
        kW / 2,
        520,
        scale,
        t * 8,
        alpha * 0.9,
        i,
        pulse,
        steps: 44,
      );
    }

    _drawFloatingSideHearts(canvas, t * 8, 0.95, pulse);
    _paintSparkleHeart(
      canvas,
      385,
      398,
      3.2 * (1.0 + 0.15 * pulse),
      t * 8,
      0.95,
      2,
      pulse,
      steps: 32,
    );
    _paintSparkleHeart(
      canvas,
      385,
      398,
      1.8 * (1.0 + 0.12 * pulse),
      t * 8,
      0.9,
      3,
      pulse,
      steps: 24,
    );

    if (hasFather) {
      _paintSparkleHeart(
        canvas,
        422,
        232,
        2.6 * (1.0 + 0.12 * pulse),
        t * 8,
        0.95,
        1,
        pulse,
        steps: 28,
      );
    }

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.8;

    final dot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    for (final p in points) {
      final shimmer = sin(t * 2 * pi * 3 + p.phase);
      final alpha =
          (0.72 + 0.28 * shimmer).clamp(0.2, 1.0) * (0.88 + 0.12 * pulse);
      final c = palette[p.colorIndex];

      glow.color = _col(c, 0.12 * alpha);
      canvas.drawCircle(Offset(p.x, p.y), 4.2, glow);

      dot.color = _col(c, 0.95 * alpha);
      canvas.drawCircle(Offset(p.x, p.y), 1.15, dot);

      if (p.hasSparkle && alpha > 0.6) {
        _drawSparkle(canvas, p.x, p.y, c, 3.4, alpha);
      }
    }

    final quoteText = hasFather
        ? 'A Family\'s Love Has No End.'
        : 'A Mother\'s Love Has No End.';
    final tp = TextPainter(
      text: TextSpan(
        text: quoteText,
        style: const TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: ['Times New Roman', 'serif'],
          fontStyle: FontStyle.italic,
          fontSize: 32,
          color: Color(0xFFFDE8F2),
          shadows: [Shadow(color: Color(0xCCFFA5CD), blurRadius: 16)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((kW - tp.width) / 2, kH - 110));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FamilySparklePainter old) =>
      old.hasFather != hasFather;
}

class _VortexParticle {
  final double targetX, targetY;
  final int colorIndex;
  final double a0, r0, speed, wob, phase, delay;
  final bool hasSparkle;

  _VortexParticle({
    required this.targetX,
    required this.targetY,
    required this.colorIndex,
    required this.a0,
    required this.r0,
    required this.speed,
    required this.wob,
    required this.phase,
    required this.delay,
    required this.hasSparkle,
  });
}

class FamilyVortexScene extends StatefulWidget {
  const FamilyVortexScene({super.key});

  @override
  State<FamilyVortexScene> createState() => _FamilyVortexSceneState();
}

class _FamilyVortexSceneState extends State<FamilyVortexScene>
    with TickerProviderStateMixin {
  late final AnimationController _swirl;
  late final AnimationController _gatherCtrl;
  late final Animation<double> _gather;
  late final List<_VortexParticle> _particles;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final r = Random(42);
    final contours = _generateFamilyContourPoints(r, includeFather: true);

    _particles = contours.map((cp) {
      return _VortexParticle(
        targetX: cp.x,
        targetY: cp.y,
        colorIndex: cp.colorIndex,
        a0: r.nextDouble() * 2 * pi,
        r0: 0.15 + r.nextDouble() * 0.9,
        speed: 1.0 + r.nextInt(3),
        wob: 1.0 + r.nextInt(3),
        phase: cp.phase,
        delay: r.nextDouble() * 0.35,
        hasSparkle: cp.hasSparkle,
      );
    }).toList();

    _swirl =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat();

    _gatherCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 6));
    _gather =
        CurvedAnimation(parent: _gatherCtrl, curve: Curves.easeInOutCubic);

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) _gatherCtrl.forward();
    });
  }

  void _restart() {
    _gatherCtrl.value = 0;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _swirl.dispose();
    _gatherCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _restart,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          SizedBox.expand(
            child: CustomPaint(
              painter: _FamilyVortexPainter(_swirl, _gather, _particles),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 600),
                opacity: _gatherCtrl.value > 0.8 ? 1.0 : 0.0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: const Text(
                    '✨ Qor parchalari qayta sochilib shakllanishi uchun ekranga bosing',
                    style: TextStyle(
                      color: Color(0xFFF4F8FF),
                      fontSize: 13,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilyVortexPainter extends CustomPainter {
  final Animation<double> swirl;
  final Animation<double> gather;
  final List<_VortexParticle> particles;

  _FamilyVortexPainter(this.swirl, this.gather, this.particles)
      : super(repaint: Listenable.merge([swirl, gather]));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final s = min(size.width / kW, size.height / kH);
    canvas.save();
    canvas.translate((size.width - kW * s) / 2, (size.height - kH * s) / 2);
    canvas.scale(s);

    final t = swirl.value;
    final g = gather.value;
    final pulse = _heartbeatPulse(t * 12);

    const cx = kW / 2;
    const cy = 520.0;

    if (g > 0.2) {
      final hAlpha = ((g - 0.2) / 0.8).clamp(0.0, 1.0);
      const waveCount = 4;
      for (var i = 0; i < waveCount; i++) {
        final p = ((t * 2.5 + i / waveCount) % 1.0);
        final scale =
            ui.lerpDouble(4.5, 22.0, Curves.easeOutCubic.transform(p))! *
                (1.0 + 0.12 * pulse);
        final a = (p < 0.15 ? p / 0.15 : (p > 0.7 ? (1.0 - p) / 0.3 : 1.0))
            .clamp(0.0, 1.0);
        _paintSparkleHeart(
          canvas,
          cx,
          cy,
          scale,
          t * 12,
          a * hAlpha * 0.9,
          i,
          pulse,
          steps: 44,
        );
      }
      _drawFloatingSideHearts(canvas, t * 12, hAlpha * 0.9, pulse);
      _paintSparkleHeart(
        canvas,
        385,
        398,
        3.2 * (1.0 + 0.14 * pulse),
        t * 12,
        hAlpha * 0.95,
        2,
        pulse,
        steps: 32,
      );
      _paintSparkleHeart(
        canvas,
        422,
        232,
        2.6 * (1.0 + 0.12 * pulse),
        t * 12,
        hAlpha * 0.95,
        1,
        pulse,
        steps: 28,
      );
    }

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.5;
    final dot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    for (final p in particles) {
      final ang = p.a0 + t * 2 * pi * p.speed;
      final rr = p.r0 * (1 + 0.08 * sin(t * 2 * pi * p.wob + p.phase));
      final swirlX = cx + cos(ang) * rr * (kW * 0.7);
      final swirlY = cy + sin(ang) * rr * (kH * 0.42);

      final localG = ((g - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      final easeG = Curves.easeInOutCubic.transform(localG);

      final spiralX = (1.0 - easeG) * sin(easeG * pi * 3.5 + p.phase) * 32.0;
      final spiralY = (1.0 - easeG) * cos(easeG * pi * 3.0 + p.phase) * 22.0;

      final shimmerX = easeG * sin(t * 2 * pi * 2.5 + p.phase) * 0.8;
      final shimmerY = easeG * cos(t * 2 * pi * 2.0 + p.phase) * 0.8;

      final currentX =
          ui.lerpDouble(swirlX, p.targetX, easeG)! + spiralX + shimmerX;
      final currentY =
          ui.lerpDouble(swirlY, p.targetY, easeG)! + spiralY + shimmerY;

      final c = palette[p.colorIndex];
      final alpha = (0.6 + 0.4 * easeG + 0.15 * sin(t * 2 * pi * 3 + p.phase))
          .clamp(0.2, 1.0);

      glow.color = _col(c, 0.12 * alpha);
      canvas.drawCircle(Offset(currentX, currentY), 4.0, glow);

      dot.color = _col(c, 0.95 * alpha);
      canvas.drawCircle(Offset(currentX, currentY), 1.2, dot);

      if (p.hasSparkle && easeG > 0.4 && alpha > 0.6) {
        _drawSparkle(canvas, currentX, currentY, c, 3.2 * easeG, alpha);
      }
    }

    if (g > 0.35) {
      final tAlpha = ((g - 0.35) / 0.65).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: 'A Family\'s Love Has No End.',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontFamilyFallback: const ['Times New Roman', 'serif'],
            fontStyle: FontStyle.italic,
            fontSize: 32,
            color: Color.fromRGBO(253, 232, 242, tAlpha),
            shadows: [
              Shadow(
                color: Color.fromRGBO(255, 165, 205, 0.75 * tAlpha),
                blurRadius: 18 + 6 * pulse,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((kW - tp.width) / 2, kH - 110));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FamilyVortexPainter old) => true;
}
